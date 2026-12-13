<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class NotificationPreference extends Model
{
    protected $fillable = [
        'user_id',
        'sensor_alert',
        'device_offline',
        'schedule_reminder',
        'tips',
        'quiet_hours',
        'quiet_start',
        'quiet_end',
    ];

    protected $casts = [
        'sensor_alert' => 'boolean',
        'device_offline' => 'boolean',
        'schedule_reminder' => 'boolean',
        'tips' => 'boolean',
        'quiet_hours' => 'boolean',
    ];

    /** Nilai bawaan saat pengguna belum pernah menyimpan preferensi. */
    public static function defaults(int $userId): self
    {
        return new self([
            'user_id' => $userId,
            'sensor_alert' => true,
            'device_offline' => true,
            'schedule_reminder' => true,
            'tips' => false,
            'quiet_hours' => false,
            'quiet_start' => '22:00:00',
            'quiet_end' => '06:00:00',
        ]);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
