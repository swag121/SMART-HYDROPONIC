<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DeviceStatusLog extends Model
{
    protected $fillable = [
        'device_id',
        'status',
        'message',
    ];

    protected $casts = [
        'logged_at' => 'datetime',
    ];

    public function device()
    {
        return $this->belongsTo(Device::class);
    }
}