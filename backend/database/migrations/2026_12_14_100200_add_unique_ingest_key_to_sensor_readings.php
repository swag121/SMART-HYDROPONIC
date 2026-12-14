<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Kunci idempotensi ingest: kiriman ulang dengan recorded_at yang sama
 * (retry ESP32 setelah timeout) tidak membuat baris kedua.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('sensor_readings', function (Blueprint $table) {
            $table->unique(['device_id', 'recorded_at'], 'sensor_readings_device_recorded_unique');
        });
    }

    public function down(): void
    {
        Schema::table('sensor_readings', function (Blueprint $table) {
            $table->dropUnique('sensor_readings_device_recorded_unique');
        });
    }
};
