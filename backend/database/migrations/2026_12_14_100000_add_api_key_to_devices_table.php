<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Kredensial perangkat: hanya hash SHA-256 yang disimpan. Plaintext hanya
 * keluar sekali lewat `php artisan device:key`, tidak pernah ke API/log/Git.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('devices', function (Blueprint $table) {
            if (! Schema::hasColumn('devices', 'api_key_hash')) {
                $table->char('api_key_hash', 64)->nullable()->unique()->after('port');
            }
            if (! Schema::hasColumn('devices', 'api_key_issued_at')) {
                $table->timestamp('api_key_issued_at')->nullable()->after('api_key_hash');
            }
        });
    }

    public function down(): void
    {
        Schema::table('devices', function (Blueprint $table) {
            $table->dropUnique(['api_key_hash']);
            $table->dropColumn(['api_key_hash', 'api_key_issued_at']);
        });
    }
};
