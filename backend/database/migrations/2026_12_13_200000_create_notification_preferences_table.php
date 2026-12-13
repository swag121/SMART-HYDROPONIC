<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Preferensi notifikasi per pengguna (desain `perangkat notifikasi.png`).
 * Satu baris per pengguna; nilai bawaan mengikuti saran di desain
 * (peringatan sensor aktif).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('notification_preferences', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->boolean('sensor_alert')->default(true);
            $table->boolean('device_offline')->default(true);
            $table->boolean('schedule_reminder')->default(true);
            $table->boolean('tips')->default(false);
            $table->boolean('quiet_hours')->default(false);
            $table->time('quiet_start')->default('22:00:00');
            $table->time('quiet_end')->default('06:00:00');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('notification_preferences');
    }
};
