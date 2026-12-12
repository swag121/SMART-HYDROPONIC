<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Setting;

class SettingController extends Controller
{
    public function index()
    {
        return response()->json(Setting::orderBy('key')->get());
    }

    public function byKey(string $key)
    {
        $setting = Setting::where('key', $key)->first();

        if ($setting === null) {
            return response()->json(['message' => 'Setting tidak ditemukan'], 404);
        }

        return response()->json($setting);
    }
}
