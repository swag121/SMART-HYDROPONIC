<?php

namespace App\Http\Controllers;

use App\Models\Device;
use App\Models\SensorSetting;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

/**
 * Ambang batas sensor per perangkat (`pengaturan sensor.png`).
 *
 * GET  /api/devices/{id}/sensor-settings  -> baris yang tersimpan (bisa kosong)
 * PUT  /api/devices/{id}/sensor-settings  -> simpan sekaligus 3 sensor
 *
 * Pengguna tanpa perangkat ini mendapat 404 dari findOrFail (pola sama dengan
 * DeviceController@show), sehingga keberadaan perangkat orang lain tidak bocor.
 */
class SensorSettingController extends Controller
{
    public const SENSORS = ['ph', 'tds', 'temp'];

    public function index(Request $request, string $deviceId)
    {
        $device = Device::where('user_id', $request->user()->id)->findOrFail($deviceId);

        return response()->json(SensorSetting::where('device_id', $device->id)->get());
    }

    public function update(Request $request, string $deviceId)
    {
        $device = Device::where('user_id', $request->user()->id)->findOrFail($deviceId);

        $validator = Validator::make($request->all(), [
            'thresholds' => 'required|array|min:1',
            'thresholds.*.sensor' => 'required|string|distinct|in:'.implode(',', self::SENSORS),
            'thresholds.*.min' => 'nullable|numeric',
            'thresholds.*.max' => 'nullable|numeric',
        ]);

        $validator->after(function ($v) use ($request) {
            foreach ($request->input('thresholds', []) as $i => $row) {
                $min = $row['min'] ?? null;
                $max = $row['max'] ?? null;
                if ($min !== null && $max !== null && (float) $min >= (float) $max) {
                    $v->errors()->add("thresholds.$i.min", 'Nilai minimum harus lebih kecil dari maksimum.');
                }
            }
        });

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Data ambang batas tidak valid.',
                'errors' => $validator->errors(),
            ], 422);
        }

        $rows = [];
        foreach ($request->input('thresholds') as $row) {
            $rows[] = SensorSetting::updateOrCreate(
                ['device_id' => $device->id, 'sensor' => $row['sensor']],
                [
                    'min_value' => $row['min'] ?? null,
                    'max_value' => $row['max'] ?? null,
                ]
            );
        }

        return response()->json($rows);
    }
}
