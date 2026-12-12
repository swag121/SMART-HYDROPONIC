<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Database dev melewatkan migrasi 2026_12_12_101731 sementara
 * DeviceController::control() dan model DeviceStatusLog sudah memakai
 * kolom-kolom ini. Migrasi ini hanya menambah kolom yang benar-benar
 * belum ada, sehingga aman dijalankan pada database yang sudah
 * memiliki sebagian struktur.
 */
return new class extends Migration
{
    private const COLUMNS = ['command', 'parameters', 'initiated_by'];

    public function up(): void
    {
        $missing = array_values(array_filter(
            self::COLUMNS,
            fn (string $column) => ! Schema::hasColumn('device_status_logs', $column)
        ));

        if ($missing === []) {
            return;
        }

        Schema::table('device_status_logs', function (Blueprint $table) use ($missing) {
            if (in_array('command', $missing, true)) {
                $table->string('command')->nullable();
            }

            if (in_array('parameters', $missing, true)) {
                $table->json('parameters')->nullable();
            }

            if (in_array('initiated_by', $missing, true)) {
                $table->string('initiated_by')->nullable();
            }
        });
    }

    public function down(): void
    {
        Schema::table('device_status_logs', function (Blueprint $table) {
            foreach (self::COLUMNS as $column) {
                if (Schema::hasColumn('device_status_logs', $column)) {
                    $table->dropColumn($column);
                }
            }
        });
    }
};
