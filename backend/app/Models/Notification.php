<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Notification extends Model
{
    protected $fillable = [
        'user_id',
        'device_id',
        'title',
        'message',
        'type',
        'alert_key',
        'read',
    ];

    protected $casts = [
        'read' => 'boolean',
        'push_sent_at' => 'datetime',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function device()
    {
        return $this->belongsTo(Device::class);
    }
}