<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SensorType extends Model
{
    protected $fillable = [
        'name',
        'unit',
    ];

    public function readings()
    {
        return $this->hasMany(SensorReading::class);
    }
}