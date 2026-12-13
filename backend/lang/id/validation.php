<?php

// Pesan validasi Bahasa Indonesia. Hanya aturan yang dipakai endpoint
// SMART HYDROPONIC + atribut penting; sisanya jatuh ke berkas bawaan.
return [
    'required' => 'Kolom :attribute wajib diisi.',
    'string' => 'Kolom :attribute harus berupa teks.',
    'email' => 'Format :attribute tidak valid.',
    'unique' => ':attribute ini sudah terdaftar. Silakan masuk menggunakan akun tersebut.',
    'exists' => ':attribute yang dipilih tidak tersedia.',
    'confirmed' => 'Konfirmasi :attribute tidak cocok.',
    'in' => ':attribute yang dipilih tidak valid.',
    'integer' => 'Kolom :attribute harus berupa angka bulat.',
    'numeric' => 'Kolom :attribute harus berupa angka.',
    'boolean' => 'Kolom :attribute harus bernilai ya atau tidak.',
    'array' => 'Kolom :attribute harus berupa daftar.',
    'date' => 'Kolom :attribute harus berupa tanggal yang valid.',
    'ip' => 'Kolom :attribute harus berupa alamat IP yang valid.',
    'max' => [
        'string' => 'Kolom :attribute tidak boleh lebih dari :max karakter.',
        'array' => 'Kolom :attribute tidak boleh lebih dari :max item.',
    ],
    'min' => [
        'string' => 'Kolom :attribute minimal :min karakter.',
        'array' => 'Kolom :attribute minimal :min item.',
    ],

    'attributes' => [
        'name' => 'Nama',
        'email' => 'Email',
        'password' => 'Kata sandi',
        'current_password' => 'Kata sandi saat ini',
        'device_id' => 'Perangkat',
        'sensor_type_id' => 'Jenis sensor',
        'value' => 'Nilai',
        'recorded_at' => 'Waktu pencatatan',
        'ip_address' => 'Alamat IP',
        'port' => 'Port',
        'is_active' => 'Status aktif',
        'status' => 'Status',
        'command' => 'Perintah',
        'type' => 'Jenis',
        'cron_expression' => 'Jadwal',
        'parameters' => 'Parameter',
    ],
];
