<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('plants', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('device_id')->nullable()->constrained()->nullOnDelete();
            $table->string('name', 80);
            $table->string('variety', 40)->nullable();
            $table->enum('stage', ['semai', 'vegetatif', 'panen'])->default('semai');
            $table->date('planted_at');
            $table->unsignedSmallInteger('slot_count');
            $table->string('rack_position', 40);
            $table->unsignedSmallInteger('harvest_days');
            $table->timestamp('harvested_at')->nullable();
            $table->text('notes')->nullable();
            $table->timestamps();

            $table->index(['user_id', 'harvested_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('plants');
    }
};
