<?php

namespace App\Http\Controllers;

use App\Models\Device;
use Illuminate\Http\Request;

/**
 * Kontrak analisis AI. Tidak ada model/provider yang dikonfigurasi, jadi
 * endpoint menjawab jujur "belum tersedia" tanpa mengarang temuan.
 */
class AiAnalysisController extends Controller
{
    public function show(Request $request)
    {
        $deviceId = $request->query('device_id');
        if ($deviceId !== null) {
            Device::where('user_id', $request->user()->id)->findOrFail($deviceId);
        }

        return response()->json([
            'available' => false,
            'provider' => null,
            'reason' => 'Layanan analisis AI belum dikonfigurasi di server.',
            'contract_version' => 1,
            'required_data' => [
                'sensor_readings: ph_value, tds_value, temperature, humidity',
            ],
            'generated_at' => null,
            'summary' => null,
            'findings' => [],
            'recommendations' => [],
            'prediction' => null,
        ]);
    }
}
