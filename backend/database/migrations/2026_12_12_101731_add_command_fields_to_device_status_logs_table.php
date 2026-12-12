<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /** Run the migrations. */
    public function up(): void
    {
        // Idempoten: kolom bisa sudah ditambahkan migrasi 2026_12_12_160000
        // pada database yang drift.
        Schema::table('device_status_logs', function (Blueprint $table) {
            if (! Schema::hasColumn('device_status_logs', 'command')) {
                $table->string('command')->nullable()->after('message');
            }

            if (! Schema::hasColumn('device_status_logs', 'parameters')) {
                $table->json('parameters')->nullable()->after('command');
            }

            if (! Schema::hasColumn('device_status_logs', 'initiated_by')) {
                $table->string('initiated_by')->nullable()->after('parameters');
            }
        });
    }

    /** Reverse the migrations. */
    public function down(): void
    {
        Schema::table('device_status_logs', function (Blueprint $table) {
            foreach (['command', 'parameters', 'initiated_by'] as $column) {
                if (Schema::hasColumn('device_status_logs', $column)) {
                    $table->dropColumn($column);
                }
            }
        });
    }
};