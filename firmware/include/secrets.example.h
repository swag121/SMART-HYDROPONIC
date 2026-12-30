#pragma once

// Salin file ini menjadi secrets.h lalu isi nilainya.
// secrets.h tidak ikut git (lihat .gitignore).

// Wi-Fi 2,4 GHz yang sama dengan jaringan yang bisa menjangkau laptop/server.
#define WIFI_SSID "NAMA_WIFI"
#define WIFI_PASSWORD "KATA_SANDI_WIFI"

// Alamat dasar Laravel API (tanpa garis miring di akhir).
// Contoh: http://10.10.10.13:8000/api
#define API_BASE_URL "http://10.10.10.13:8000/api"

// Kredensial perangkat dari: php artisan device:key <id>
#define DEVICE_KEY "dev_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
