<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('harvests', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('plant_id')->constrained()->cascadeOnDelete();
            $table->decimal('weight_kg', 8, 2)->nullable();
            $table->text('note')->nullable();
            $table->timestamp('harvested_at');
            $table->timestamps();

            $table->index(['user_id', 'harvested_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('harvests');
    }
};
