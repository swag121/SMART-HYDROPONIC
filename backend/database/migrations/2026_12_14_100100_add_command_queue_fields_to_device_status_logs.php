<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Antrean perintah: status jujur (pending -> acknowledged/failed/expired),
 * tenggat supaya perintah basi tidak dieksekusi, dan waktu ack perangkat.
 */
return new class extends Migration
{
    private const STATUSES = [
        'online', 'offline', 'error', 'command_sent',
        'pending', 'acknowledged', 'failed', 'expired',
    ];

    public function up(): void
    {
        Schema::table('device_status_logs', function (Blueprint $table) {
            if (! Schema::hasColumn('device_status_logs', 'expires_at')) {
                $table->timestamp('expires_at')->nullable()->after('parameters');
            }
            if (! Schema::hasColumn('device_status_logs', 'acknowledged_at')) {
                $table->timestamp('acknowledged_at')->nullable()->after('expires_at');
            }
        });

        if (DB::getDriverName() !== 'mysql') {
            return; // sqlite menyimpan enum sebagai varchar
        }

        $type = DB::selectOne("SHOW COLUMNS FROM device_status_logs WHERE Field = 'status'")->Type ?? '';
        if (str_contains($type, "'pending'")) {
            return;
        }

        Schema::table('device_status_logs', function (Blueprint $table) {
            $table->enum('status', self::STATUSES)->change();
        });
    }

    public function down(): void
    {
        DB::table('device_status_logs')
            ->whereIn('status', ['pending', 'acknowledged', 'failed', 'expired'])
            ->update(['status' => 'command_sent']);

        if (DB::getDriverName() === 'mysql') {
            Schema::table('device_status_logs', function (Blueprint $table) {
                $table->enum('status', ['online', 'offline', 'error', 'command_sent'])->change();
            });
        }

        Schema::table('device_status_logs', function (Blueprint $table) {
            $table->dropColumn(['expires_at', 'acknowledged_at']);
        });
    }
};
