<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Setting extends Model
{
    protected $fillable = [
        'key',
        'value',
        'description',
    ];

    public function scopeByKey($query, $key)
    {
        return $query->where('key', $key)->first();
    }
}