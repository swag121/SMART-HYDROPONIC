<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * device_status_logs.status adalah ENUM('online','offline','error') NOT NULL,
 * padahal DeviceController::control() mencatat baris log perintah tanpa
 * status. Nilai 'command_sent' ditambahkan supaya log perintah jujur
 * (bukan diklaim 'online') dan insert tidak gagal.
 */
return new class extends Migration
{
    private const VALUES = ['online', 'offline', 'error', 'command_sent'];

    public function up(): void
    {
        if (DB::getDriverName() !== 'mysql') {
            return; // PostgreSQL/Supabase: status disimpan sebagai varchar
        }

        $current = DB::selectOne("SHOW COLUMNS FROM device_status_logs WHERE Field = 'status'");
        $type = $current->Type ?? '';

        if (str_contains($type, "'command_sent'")) {
            return;
        }

        Schema::table('device_status_logs', function (Blueprint $table) {
            $table->enum('status', self::VALUES)->change();
        });
    }

    public function down(): void
    {
        DB::table('device_status_logs')->where('status', 'command_sent')->update(['status' => 'online']);

        if (DB::getDriverName() !== 'mysql') {
            return;
        }

        Schema::table('device_status_logs', function (Blueprint $table) {
            $table->enum('status', ['online', 'offline', 'error'])->change();
        });
    }
};
