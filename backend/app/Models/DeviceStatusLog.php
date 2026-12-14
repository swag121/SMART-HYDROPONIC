<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DeviceStatusLog extends Model
{
    protected $fillable = [
        'device_id',
        'status',
        'message',
        'command',
        'parameters',
        'initiated_by',
        'expires_at',
        'acknowledged_at',
    ];

    protected $casts = [
        'logged_at' => 'datetime',
        'parameters' => 'array',
        'expires_at' => 'datetime',
        'acknowledged_at' => 'datetime',
    ];

    public function device()
    {
        return $this->belongsTo(Device::class);
    }
}