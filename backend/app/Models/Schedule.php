<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Schedule extends Model
{
    use HasFactory;

    protected $fillable = [
        'device_id',
        'name',
        'cron_expression',
        'duration_minutes',
        'is_active',
    ];

    protected $casts = [
        'is_active' => 'boolean',
        'device_id' => 'integer',
        'duration_minutes' => 'integer',
    ];

    public function device()
    {
        return $this->belongsTo(Device::class);
    }
}