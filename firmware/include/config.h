#pragma once

#include <Arduino.h>

// ---- Pin mengikuti dashboard AquaCore ESP32 Pro ----
static constexpr uint8_t PIN_PH_ADC      = 34; // D34 (ADC1)
static constexpr uint8_t PIN_TDS_ADC     = 35; // D35 (ADC1)
static constexpr uint8_t PIN_DS18B20     = 4;  // D4
static constexpr uint8_t PIN_FLOW        = 27; // D27
static constexpr uint8_t PIN_RELAY_1     = 25; // Pompa 1 (TDS)
static constexpr uint8_t PIN_RELAY_2     = 26; // Pompa 2 (pH)

// Firmware AquaCore asli memakai relay Active HIGH: HIGH = ON, LOW = OFF.
static constexpr bool RELAY_ACTIVE_LOW = false;

// ---- Kalibrasi (tester 6.18 pH) ----
// 23 Des 2026: probe di larutan buffer pH 4 -> 1.353 V (rata-rata 64 sampel).
// Dengan slope -5,700 pH/V: V7 = 1.353 - (4 - 7)/(-5.700) = 0.827 V.
static constexpr float PH_REF_VOLT_7   = 0.827f;  // tegangan saat pH 7 (dari kalibrasi buffer pH 4)
static constexpr float PH_SLOPE_PH_PER_V = -5.700f;
static constexpr float PH_DIVIDER      = 1.000f;
static constexpr bool  PH_NERNST_ENABLE = true;
static constexpr float PH_TEMP_REF_C   = 25.0f;
static constexpr float TDS_K_VALUE     = 5.24f;   // dikalibrasi ke tester
static constexpr float TEMP_OFFSET_C   = 0.0f;

// ---- Interval ----
static constexpr uint32_t SENSOR_INTERVAL_MS    = 30000; // 30 dtk (hemat & tidak ganggu relay)
static constexpr uint32_t HEARTBEAT_INTERVAL_MS = 60000; // 60 dtk
static constexpr uint32_t COMMANDS_POLL_MS      = 7000;  // 7 dtk
static constexpr uint16_t HTTP_TIMEOUT_MS       = 5000;
