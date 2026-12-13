<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Harvest */
class HarvestResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $planted = $this->plant?->planted_at;

        return [
            'id' => $this->id,
            'plant_id' => $this->plant_id,
            'plant_name' => $this->plant?->name,
            'planted_at' => $planted?->toDateString(),
            'weight_kg' => $this->weight_kg,
            'note' => $this->note,
            'harvested_at' => $this->harvested_at?->toIso8601String(),
            'duration_days' => $planted === null
                ? null
                : max(0, (int) $planted->diffInDays($this->harvested_at, false)),
        ];
    }
}
