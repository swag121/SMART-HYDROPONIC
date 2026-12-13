<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Ambang batas satu sensor pada satu perangkat. Nilai null berarti
 * "belum diatur" (perangkat sendiri yang menentukan), bukan nol.
 */
class SensorSetting extends Model
{
    protected $fillable = [
        'device_id',
        'sensor',
        'min_value',
        'max_value',
    ];

    protected $casts = [
        'min_value' => 'float',
        'max_value' => 'float',
    ];

    public function device()
    {
        return $this->belongsTo(Device::class);
    }
}

