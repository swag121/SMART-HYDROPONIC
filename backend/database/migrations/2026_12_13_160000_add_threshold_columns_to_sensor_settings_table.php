<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Tabel `sensor_settings` (2026_12_12_144226) masih kosong: hanya id + timestamps.
 * Di sini kolom ambang batas per perangkat ditambahkan supaya layar
 * `pengaturan sensor.png` punya tempat menyimpan yang nyata.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('sensor_settings', function (Blueprint $table) {
            $table->foreignId('device_id')->after('id')->constrained()->cascadeOnDelete();
            $table->string('sensor', 16)->after('device_id'); // ph | tds | temp
            $table->decimal('min_value', 8, 2)->nullable()->after('sensor');
            $table->decimal('max_value', 8, 2)->nullable()->after('min_value');
            $table->unique(['device_id', 'sensor']);
        });
    }

    public function down(): void
    {
        Schema::table('sensor_settings', function (Blueprint $table) {
            $table->dropUnique(['device_id', 'sensor']);
            $table->dropConstrainedForeignId('device_id');
            $table->dropColumn(['sensor', 'min_value', 'max_value']);
        });
    }
};
