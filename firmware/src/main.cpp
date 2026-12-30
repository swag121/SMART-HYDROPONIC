#include <Arduino.h>
#include <WiFi.h>
#include <HTTPClient.h>
#include <ArduinoJson.h>
#include <OneWire.h>
#include <DallasTemperature.h>
#include <time.h>

#include "config.h"
#include "secrets.h"

OneWire oneWire(PIN_DS18B20);
DallasTemperature ds18b20(&oneWire);

// ---------- State ----------
float phFiltered = 0.0f;
bool  phFilterInit = false;

volatile uint32_t flowPulses = 0;
portMUX_TYPE flowMux = portMUX_INITIALIZER_UNLOCKED;

uint32_t lastSensorAt = 0;
uint32_t lastHeartbeatAt = 0;
uint32_t lastCommandPollAt = 0;
uint32_t nextSensorAllowedAt = 0;
uint32_t nextHeartbeatAllowedAt = 0;
uint32_t nextCommandsAllowedAt = 0;

// Payload pending untuk retry idempoten: recorded_at tidak diubah saat retry.
bool     pendingReading = false;
String   pendingReadingJson;
String   pendingRecordedAt;

// Auto-off pompa (durasi dari parameter perintah)
uint32_t relay1OffAt = 0;
uint32_t relay2OffAt = 0;

// State relay yang diinginkan (di-assert ulang di loop agar pin stabil).
bool relay1On = false;
bool relay2On = false;

void IRAM_ATTR onFlowPulse() {
  portENTER_CRITICAL_ISR(&flowMux);
  flowPulses++;
  portEXIT_CRITICAL_ISR(&flowMux);
}

void setRelay(uint8_t pin, bool on) {
  if (RELAY_ACTIVE_LOW) {
    // Open-drain: ON = tarik pin ke LOW (GND), OFF = lepas (high-Z).
    pinMode(pin, OUTPUT_OPEN_DRAIN);
    digitalWrite(pin, on ? LOW : HIGH);
  } else {
    pinMode(pin, OUTPUT);
    digitalWrite(pin, on ? HIGH : LOW);
  }
}

void setRelay1(bool on) {
  relay1On = on;
  setRelay(PIN_RELAY_1, on);
}

void setRelay2(bool on) {
  relay2On = on;
  setRelay(PIN_RELAY_2, on);
}

void relaysOffEarly() {
  // Dipanggil paling awal: cegah pin floating saat boot (relay active-HIGH
  // bisa ikut nyala dan menarik arus -> ESP brownout/restart).
  pinMode(PIN_RELAY_1, OUTPUT);
  digitalWrite(PIN_RELAY_1, LOW);
  pinMode(PIN_RELAY_2, OUTPUT);
  digitalWrite(PIN_RELAY_2, LOW);
}

void connectWifi() {
  if (WiFi.status() == WL_CONNECTED) return;
  WiFi.mode(WIFI_STA);
  // Ambang default WPA2 menolak hotspot WPA3-SAE, sedangkan ambang WPA3
  // menolak AP WPA2. Coba WPA2 dulu, lalu WPA3 bila belum tersambung.
  const wifi_auth_mode_t modes[] = {WIFI_AUTH_WPA2_PSK, WIFI_AUTH_WPA3_PSK};
  for (wifi_auth_mode_t mode : modes) {
    Serial.printf("[WIFI] Menyambung ke %s (%s) ...\n", WIFI_SSID,
                  mode == WIFI_AUTH_WPA3_PSK ? "WPA3" : "WPA2");
    WiFi.setMinSecurity(mode);
    WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
    uint32_t start = millis();
    while (WiFi.status() != WL_CONNECTED && millis() - start < 10000) {
      delay(250);
      Serial.print('.');
    }
    Serial.println();
    if (WiFi.status() == WL_CONNECTED) {
      Serial.printf("[WIFI] Terhubung, IP=%s\n", WiFi.localIP().toString().c_str());
      return;
    }
    Serial.printf("[WIFI] Status=%d (mode %s)\n", (int)WiFi.status(),
                  mode == WIFI_AUTH_WPA3_PSK ? "WPA3" : "WPA2");
    WiFi.disconnect();
    delay(500);
  }
  Serial.println("[WIFI] Gagal, akan coba lagi nanti.");
}

void syncTime() {
  configTime(0, 0, "pool.ntp.org", "time.nist.gov", "time.google.com");
  time_t now = time(nullptr);
  uint32_t start = millis();
  while (now < 1700000000 && millis() - start < 10000) {
    delay(250);
    now = time(nullptr);
  }
  if (now >= 1700000000) {
    Serial.println("[NTP] Waktu tersinkron (UTC).");
  } else {
    Serial.println("[NTP] Belum tersinkron; recorded_at akan memakai jam server.");
  }
}

bool currentUtcIso(char* out, size_t outLen) {
  time_t now = time(nullptr);
  if (now < 1700000000) return false;
  struct tm tmUtc;
  gmtime_r(&now, &tmUtc);
  strftime(out, outLen, "%Y-%m-%dT%H:%M:%SZ", &tmUtc);
  return true;
}

// ---------- Sensor ----------
bool readTemperature(float& tempOut) {
  ds18b20.requestTemperatures();
  float t = ds18b20.getTempCByIndex(0);
  if (t == DEVICE_DISCONNECTED_C || t < -10.0f || t > 60.0f) {
    static uint32_t lastLog = 0;
    if (millis() - lastLog > 10000) {
      lastLog = millis();
      Serial.printf("[TEMP] Tidak valid: raw=%.2f devices=%d\n", t, ds18b20.getDeviceCount());
    }
    return false;
  }
  tempOut = t + TEMP_OFFSET_C;
  return true;
}

bool readPh(float& phOut) {
  // Rata-rata 16 sampel ADC untuk meredam noise analog.
  uint32_t sumMv = 0;
  for (int i = 0; i < 16; i++) {
    sumMv += analogReadMilliVolts(PIN_PH_ADC);
    delayMicroseconds(200);
  }
  float v = (sumMv / 16.0f) / 1000.0f / PH_DIVIDER;
  if (!phFilterInit) {
    phFiltered = v;
    phFilterInit = true;
  } else {
    phFiltered = phFiltered * 0.92f + v * 0.08f;
  }

  float tempC = PH_TEMP_REF_C;
  float t = 0.0f;
  float correction = 1.0f;
  if (PH_NERNST_ENABLE && readTemperature(t)) {
    tempC = t;
    correction = (273.15f + PH_TEMP_REF_C) / (273.15f + tempC);
  }

  float ph = 7.0f + (phFiltered - PH_REF_VOLT_7) * PH_SLOPE_PH_PER_V * correction;
  if (ph < 0.0f || ph > 14.0f) return false;
  phOut = ph;
  return true;
}

bool readTds(float& tdsOut) {
  float v = analogReadMilliVolts(PIN_TDS_ADC) / 1000.0f;
  if (v < 0.05f) return false; // probe kering / belum mengeluarkan tegangan

  float tds = TDS_K_VALUE *
              (133.42f * v * v * v - 255.86f * v * v + 857.39f * v) * 0.5f;

  float t = 0.0f;
  if (readTemperature(t)) {
    tds *= 1.0f + 0.02f * (t - 25.0f);
  }

  if (tds < 0.0f || tds > 10000.0f) return false;
  tdsOut = tds;
  return true;
}

// ---------- HTTP helpers ----------
int httpPostJson(const String& url, const String& body, String& response) {
  HTTPClient http;
  http.setTimeout(HTTP_TIMEOUT_MS);
  http.setReuse(false);
  if (!http.begin(url)) return -1;
  http.addHeader("Content-Type", "application/json");
  http.addHeader("Accept", "application/json");
  http.addHeader("X-Device-Key", DEVICE_KEY);
  int code = http.POST(body);
  response = http.getString();
  http.end();
  return code;
}

int httpGet(const String& url, String& response) {
  HTTPClient http;
  http.setTimeout(HTTP_TIMEOUT_MS);
  http.setReuse(false);
  if (!http.begin(url)) return -1;
  http.addHeader("Accept", "application/json");
  http.addHeader("X-Device-Key", DEVICE_KEY);
  int code = http.GET();
  response = http.getString();
  http.end();
  return code;
}

int httpAck(long commandId, const char* status, const String& message) {
  HTTPClient http;
  http.setTimeout(HTTP_TIMEOUT_MS);
  http.setReuse(false);
  String url = String(API_BASE_URL) + "/device/commands/" + String(commandId) + "/ack";
  if (!http.begin(url)) return -1;
  http.addHeader("Content-Type", "application/json");
  http.addHeader("Accept", "application/json");
  http.addHeader("X-Device-Key", DEVICE_KEY);
  JsonDocument doc;
  doc["status"] = status;
  if (message.length() > 0) doc["message"] = message;
  String body;
  serializeJson(doc, body);
  int code = http.POST(body);
  http.end();
  return code;
}

// ---------- Sending ----------
void sendHeartbeat() {
  if (millis() < nextHeartbeatAllowedAt) return;
  if (WiFi.status() != WL_CONNECTED) return;

  String url = String(API_BASE_URL) + "/device/heartbeat";
  String response;
  int code = httpPostJson(url, "{}", response);
  if (code == 200 || code == 201) {
    Serial.println("[HB] OK");
    nextHeartbeatAllowedAt = millis() + HEARTBEAT_INTERVAL_MS;
  } else if (code == 429) {
    Serial.println("[HB] 429 rate limit");
    nextHeartbeatAllowedAt = millis() + 15000UL;
  } else {
    Serial.printf("[HB] Gagal HTTP %d: %s\n", code, response.c_str());
    nextHeartbeatAllowedAt = millis() + 10000UL;
  }
  lastHeartbeatAt = millis();
}

void sendSensorReading() {
  if (millis() < nextSensorAllowedAt) return;
  if (WiFi.status() != WL_CONNECTED) return;

  if (!pendingReading) {
    float ph = 0.0f, tds = 0.0f, temp = 0.0f;
    bool phOk = readPh(ph);
    bool tdsOk = readTds(tds);
    bool tempOk = readTemperature(temp);

    if (!phOk && !tdsOk && !tempOk) {
      Serial.println("[SENSOR] Tidak ada sensor valid; kirim ditunda.");
      return;
    }

    JsonDocument doc;
    if (phOk)   doc["ph_value"] = ph;
    if (tdsOk)  doc["tds_value"] = tds;
    if (tempOk) doc["temperature"] = temp;

    char iso[32];
    if (currentUtcIso(iso, sizeof(iso))) {
      pendingRecordedAt = String(iso);
      doc["recorded_at"] = pendingRecordedAt;
    } else {
      pendingRecordedAt = "";
    }

    pendingReadingJson = "";
    serializeJson(doc, pendingReadingJson);
    pendingReading = true;
    Serial.printf("[SENSOR] Payload: %s\n", pendingReadingJson.c_str());
  }

  String url = String(API_BASE_URL) + "/sensor-readings";
  String response;
  int code = httpPostJson(url, pendingReadingJson, response);

  if (code == 200 || code == 201) {
    Serial.printf("[SENSOR] Terkirim HTTP %d\n", code);
    pendingReading = false;
    lastSensorAt = millis();
    nextSensorAllowedAt = millis() + SENSOR_INTERVAL_MS;
  } else if (code == 429) {
    Serial.println("[SENSOR] 429 rate limit, tunggu Retry-After");
    nextSensorAllowedAt = millis() + 15000UL;
  } else if (code == 409) {
    Serial.println("[SENSOR] 409 konflik timestamp; buat pengukuran baru.");
    pendingReading = false;
    nextSensorAllowedAt = millis() + SENSOR_INTERVAL_MS;
  } else if (code == 422 || code == 401 || code == 403) {
    Serial.printf("[SENSOR] Ditolak HTTP %d: %s\n", code, response.c_str());
    pendingReading = false;
    nextSensorAllowedAt = millis() + SENSOR_INTERVAL_MS;
  } else {
    Serial.printf("[SENSOR] Gagal HTTP %d; retry dengan recorded_at sama.\n", code);
    nextSensorAllowedAt = millis() + 5000UL;
  }
}

void pollCommands() {
  if (millis() < nextCommandsAllowedAt) return;
  if (WiFi.status() != WL_CONNECTED) return;

  String url = String(API_BASE_URL) + "/device/commands";
  String response;
  int code = httpGet(url, response);
  nextCommandsAllowedAt = millis() + COMMANDS_POLL_MS;

  if (code != 200) {
    if (code == 429) Serial.println("[CMD] 429 rate limit");
    return;
  }

  JsonDocument doc;
  DeserializationError err = deserializeJson(doc, response);
  if (err) return;
  if (!doc.is<JsonArray>()) return;

  for (JsonObject cmd : doc.as<JsonArray>()) {
    long id = cmd["id"] | -1L;
    const char* name = cmd["command"] | "";
    if (id < 0 || strlen(name) == 0) continue;

    Serial.printf("[CMD] #%ld %s\n", id, name);
    bool ok = true;
    String note;

    if (strcmp(name, "pompa_on") == 0) {
      setRelay1(true);
      note = "relay1 on";
      long duration = cmd["parameters"]["duration_seconds"] | 0L;
      relay1OffAt = duration > 0 ? millis() + (uint32_t)duration * 1000UL : 0;
    } else if (strcmp(name, "pompa_off") == 0) {
      setRelay1(false);
      relay1OffAt = 0;
      note = "relay1 off";
    } else if (strcmp(name, "nutrisi_on") == 0) {
      setRelay2(true);
      note = "relay2 on";
      long duration = cmd["parameters"]["duration_seconds"] | 0L;
      relay2OffAt = duration > 0 ? millis() + (uint32_t)duration * 1000UL : 0;
    } else if (strcmp(name, "nutrisi_off") == 0) {
      setRelay2(false);
      relay2OffAt = 0;
      note = "relay2 off";
    } else if (strcmp(name, "mati") == 0) {
      setRelay1(false);
      setRelay2(false);
      relay1OffAt = 0;
      relay2OffAt = 0;
      note = "semua pompa mati";
    } else if (strcmp(name, "peringatan") == 0) {
      note = "peringatan diterima";
    } else if (strcmp(name, "status_refresh") == 0) {
      note = "status_refresh";
    } else {
      ok = false;
      note = "perintah tidak dikenal";
    }

    httpAck(id, ok ? "acknowledged" : "failed", note);
  }
}

void handleRelayTimers() {
  if (relay1OffAt != 0 && (int32_t)(millis() - relay1OffAt) >= 0) {
    setRelay1(false);
    relay1OffAt = 0;
    Serial.println("[RELAY] Pompa 1 auto-off.");
  }
  if (relay2OffAt != 0 && (int32_t)(millis() - relay2OffAt) >= 0) {
    setRelay2(false);
    relay2OffAt = 0;
    Serial.println("[RELAY] Pompa 2 auto-off.");
  }
  // Assert ulang state relay tiap loop: jaga pin tetap stabil walau sibuk HTTP.
  digitalWrite(PIN_RELAY_1, (relay1On ^ RELAY_ACTIVE_LOW) ? HIGH : LOW);
  digitalWrite(PIN_RELAY_2, (relay2On ^ RELAY_ACTIVE_LOW) ? HIGH : LOW);
}

void setup() {
  // Relay OFF paling awal: pin floating saat boot bisa menyalakan pompa.
  relaysOffEarly();

  Serial.begin(115200);
  delay(200);
  Serial.println("\n=== SmartHydro ESP32 Firmware ===");

  pinMode(PIN_PH_ADC, INPUT);
  pinMode(PIN_TDS_ADC, INPUT);
  pinMode(PIN_FLOW, INPUT_PULLUP);
  attachInterrupt(digitalPinToInterrupt(PIN_FLOW), onFlowPulse, FALLING);

  setRelay1(false);
  setRelay2(false);

  ds18b20.begin();

  connectWifi();
  syncTime();

  lastSensorAt = 0;
  lastHeartbeatAt = 0;
  lastCommandPollAt = 0;
  nextSensorAllowedAt = 0;
  nextHeartbeatAllowedAt = 0;
  nextCommandsAllowedAt = 0;
}

void loop() {
  if (WiFi.status() != WL_CONNECTED) {
    static uint32_t lastReconnectAttempt = 0;
    if (millis() - lastReconnectAttempt > 5000) {
      lastReconnectAttempt = millis();
      connectWifi();
      if (WiFi.status() == WL_CONNECTED) syncTime();
    }
    return;
  }

  sendHeartbeat();
  sendSensorReading();
  pollCommands();
  handleRelayTimers();

  delay(50);
}
