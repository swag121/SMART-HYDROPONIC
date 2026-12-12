<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SensorReading extends Model
{
    protected $fillable = [
        'device_id',
        'sensor_type_id',
        'value',
        'ph_value',
        'tds_value',
        'temperature',
        'humidity',
        'recorded_at',
    ];

    protected $casts = [
        'value' => 'decimal:2',
        'ph_value' => 'decimal:2',
        'tds_value' => 'decimal:2',
        'temperature' => 'decimal:2',
        'humidity' => 'decimal:2',
        'recorded_at' => 'datetime',
    ];

    public function device(): BelongsTo
    {
        return $this->belongsTo(Device::class);
    }

    public function sensorType(): BelongsTo
    {
        return $this->belongsTo(SensorType::class);
    }
}