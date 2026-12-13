<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Durasi aktuator (menit) dibutuhkan layar `tambah jadwal.png` (kolom DURASI).
 * Aditif & nullable: baris lama tidak berubah, tidak ada data yang hilang.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('schedules', function (Blueprint $table) {
            $table->unsignedSmallInteger('duration_minutes')->nullable()->after('cron_expression');
        });
    }

    public function down(): void
    {
        Schema::table('schedules', function (Blueprint $table) {
            $table->dropColumn('duration_minutes');
        });
    }
};
