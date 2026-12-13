<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Harvest extends Model
{
    protected $fillable = [
        'user_id',
        'plant_id',
        'weight_kg',
        'note',
        'harvested_at',
    ];

    protected $casts = [
        'harvested_at' => 'datetime',
        'weight_kg' => 'float',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function plant()
    {
        return $this->belongsTo(Plant::class);
    }
}
