<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Plant */
class PlantResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $today = now()->timezone('Asia/Jakarta')->startOfDay();
        $age = $this->planted_at === null
            ? 0
            : max(0, (int) $this->planted_at->copy()->timezone('Asia/Jakarta')->startOfDay()->diffInDays($today, false));
        $daysToHarvest = $this->harvest_days === null
            ? null
            : max(0, $this->harvest_days - $age);
        $progress = $this->harvest_days
            ? min(100, (int) round($age / $this->harvest_days * 100))
            : 0;

        return [
            'id' => $this->id,
            'name' => $this->name,
            'variety' => $this->variety,
            'stage' => $this->stage,
            'device_id' => $this->device_id,
            'planted_at' => $this->planted_at?->toDateString(),
            'slot_count' => $this->slot_count,
            'rack_position' => $this->rack_position,
            'harvest_days' => $this->harvest_days,
            'age_days' => $age,
            'days_to_harvest' => $daysToHarvest,
            'progress_percent' => $progress,
            'harvested_at' => $this->harvested_at?->toIso8601String(),
            'notes' => $this->notes,
        ];
    }
}
