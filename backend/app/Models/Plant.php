<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Plant extends Model
{
    protected $fillable = [
        'user_id',
        'device_id',
        'name',
        'variety',
        'stage',
        'planted_at',
        'slot_count',
        'rack_position',
        'harvest_days',
        'harvested_at',
        'notes',
    ];

    protected $casts = [
        'planted_at' => 'date',
        'harvested_at' => 'datetime',
        'slot_count' => 'integer',
        'harvest_days' => 'integer',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function device()
    {
        return $this->belongsTo(Device::class);
    }

    public function harvests()
    {
        return $this->hasMany(Harvest::class);
    }

    public function careLogs()
    {
        return $this->hasMany(CareLog::class);
    }
}
