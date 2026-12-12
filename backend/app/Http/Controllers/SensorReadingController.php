<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\SensorReading;
use App\Models\Device;
use App\Models\SensorType;
use App\Services\SensorNotificationService;

class SensorReadingController extends Controller
{
    /** 
     * Display a listing of the resource.
     */
    public function index(Request $request)
    {
        $limit = min((int) $request->query('limit', 50), 200);

        $readings = SensorReading::with('device', 'sensorType')
            ->whereHas('device', fn ($q) => $q->where('user_id', $request->user()->id))
            ->when($request->query('device_id'), fn ($q, $id) => $q->where('device_id', $id))
            ->orderByDesc('recorded_at')
            ->orderByDesc('id')
            ->take($limit)
            ->get();

        return response()->json($readings);
    }

    /** 
     * Store a newly created resource in storage.
     * ESP32 POST endpoint: /api/sensor-readings
     */
    public function store(Request $request, SensorNotificationService $sensorNotifications)
    {
        $validated = $request->validate([
            'device_id' => 'required|exists:devices,id',
            'sensor_type_id' => 'nullable|exists:sensor_types,id',
            'value' => 'nullable|numeric',
            'ph_value' => 'nullable|numeric|between:0,14',
            'tds_value' => 'nullable|numeric|between:0,5000',
            'temperature' => 'nullable|numeric|between:-10,60',
            'humidity' => 'nullable|numeric|between:0,100',
            'recorded_at' => 'nullable|date',
        ]);

        $reading = SensorReading::create($validated);

        // Stored first, then evaluated: a notification failure never blocks the reading.
        $sensorNotifications->handle($reading);

        return response()->json($reading, 201);
    }

    /** 
     * Display the specified resource.
     */
    public function show(Request $request, string $id)
    {
        $reading = $this->owned($request, $id)->load('device', 'sensorType');
        return response()->json($reading);
    }

    /** 
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $reading = $this->owned($request, $id);
        $validated = $request->validate([
            'value' => 'nullable|numeric',
            'ph_value' => 'nullable|numeric|between:0,14',
            'tds_value' => 'nullable|numeric|between:0,5000',
            'temperature' => 'nullable|numeric|between:-10,60',
            'humidity' => 'nullable|numeric|between:0,100',
        ]);

        $reading->update($validated);

        return response()->json($reading);
    }

    /** 
     * Remove the specified resource from storage.
     */
    public function destroy(Request $request, string $id)
    {
        $this->owned($request, $id)->delete();

        return response()->json(['message' => 'Deleted']);
    }

    /**
     * Pembacaan hanya bisa diakses pemilik perangkatnya.
     */
    private function owned(Request $request, string $id): SensorReading
    {
        return SensorReading::whereHas(
            'device',
            fn ($q) => $q->where('user_id', $request->user()->id)
        )->findOrFail($id);
    }
}