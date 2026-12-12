<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('notifications', function (Blueprint $table) {
            $table->foreignId('device_id')->nullable()->after('user_id')->constrained()->nullOnDelete();
            // e.g. "ph.high" / "temperature.low" - identifies sensor + condition
            $table->string('alert_key', 50)->nullable()->after('type');
            $table->index(['device_id', 'alert_key', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::table('notifications', function (Blueprint $table) {
            $table->dropIndex(['device_id', 'alert_key', 'created_at']);
            $table->dropConstrainedForeignId('device_id');
            $table->dropColumn('alert_key');
        });
    }
};
