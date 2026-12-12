<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Penanda waktu push FCM benar-benar terkirim. Dipakai job queue supaya
 * job yang diulang tidak mengirim notifikasi yang sama dua kali, dan
 * supaya tidak ada klaim "terkirim" sebelum Firebase membalas sukses.
 */
return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasColumn('notifications', 'push_sent_at')) {
            return;
        }

        Schema::table('notifications', function (Blueprint $table) {
            $table->timestamp('push_sent_at')->nullable()->after('read');
        });
    }

    public function down(): void
    {
        if (! Schema::hasColumn('notifications', 'push_sent_at')) {
            return;
        }

        Schema::table('notifications', function (Blueprint $table) {
            $table->dropColumn('push_sent_at');
        });
    }
};
