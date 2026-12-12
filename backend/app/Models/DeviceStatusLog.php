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
    ];

    protected $casts = [
        'logged_at' => 'datetime',
        'parameters' => 'array',
    ];

    public function device()
    {
        return $this->belongsTo(Device::class);
    }
}