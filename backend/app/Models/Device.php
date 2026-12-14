<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

class Device extends Model
{
    /** Perangkat dianggap offline setelah 5 menit tanpa heartbeat (5x interval 60 dtk). */
    public const OFFLINE_AFTER_MINUTES = 5;

    protected $fillable = [
        'user_id',
        'name',
        'type',
        'status',
        'last_seen',
        'ip_address',
        'port',
    ];

    /** Hash & waktu terbit kredensial tidak perlu ikut JSON response. */
    protected $hidden = ['api_key_hash', 'api_key_issued_at'];

    protected $casts = [
        'last_seen' => 'datetime',
        'api_key_issued_at' => 'datetime',
    ];

    /**
     * Terbitkan kredensial baru (rotasi: hash lama langsung tidak berlaku).
     * Plaintext hanya dikembalikan ke pemanggil, tidak disimpan di mana pun.
     */
    public function issueApiKey(): string
    {
        $plain = 'dev_'.Str::random(48);

        $this->forceFill([
            'api_key_hash' => hash('sha256', $plain),
            'api_key_issued_at' => now(),
        ])->save();

        return $plain;
    }

    /** Cabut kredensial: request berikutnya dengan key lama ditolak. */
    public function revokeApiKey(): void
    {
        $this->forceFill(['api_key_hash' => null, 'api_key_issued_at' => null])->save();
    }

    /** Cari perangkat dari kredensial mentah; null bila tidak ada/dicabut. */
    public static function findByApiKey(string $plain): ?self
    {
        return static::where('api_key_hash', hash('sha256', $plain))->first();
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function schedules()
    {
        return $this->hasMany(Schedule::class);
    }

    public function sensorReadings()
    {
        return $this->hasMany(SensorReading::class);
    }

    public function statusLog()
    {
        return $this->hasMany(DeviceStatusLog::class);
    }

    public function sensorSettings()
    {
        return $this->hasMany(SensorSetting::class);
    }
}
