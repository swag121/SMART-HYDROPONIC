<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /** Run the migrations. */
    public function up(): void
    {
        Schema::table('device_status_logs', function (Blueprint $table) {
            $table->string('command')->nullable()->after('message');
            $table->json('parameters')->nullable()->after('command');
            $table->string('initiated_by')->nullable()->after('parameters');
        });
    }

    /** Reverse the migrations. */
    public function down(): void
    {
        Schema::table('device_status_logs', function (Blueprint $table) {
            $table->dropColumn(['command', 'parameters', 'initiated_by']);
        });
    }
};