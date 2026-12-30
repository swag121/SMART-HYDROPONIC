<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;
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
     * ESP32 POST endpoint: /api/sensor-readings (middleware device.auth).
     */
    public function store(Request $request, SensorNotificationService $sensorNotifications)
    {
        $device = $request->attributes->get('authenticated_device');
        if (! $device) {
            return response()->json(['message' => 'Kredensial perangkat tidak valid.'], 401);
        }

        // Identitas datang dari X-Device-Key, bukan body: perangkat tidak bisa
        // mengirim data atas nama perangkat lain.
        $bodyDeviceId = $request->input('device_id');
        if ($bodyDeviceId !== null && (int) $bodyDeviceId !== $device->id) {
            return response()->json(['message' => 'Perangkat tidak berhak mengirim data perangkat lain.'], 403);
        }

        $unknown = array_diff(array_keys($request->all()), [
            'device_id', 'sensor_type_id', 'value', 'ph_value',
            'tds_value', 'temperature', 'humidity', 'recorded_at',
        ]);
        if ($unknown) {
            throw ValidationException::withMessages([
                'payload' => 'Field tidak didukung: '.implode(', ', $unknown).'.',
            ]);
        }

        // Payload tanpa satu pun nilai sensor bukan data; jangan disimpan kosong.
        if (collect(['value', 'ph_value', 'tds_value', 'temperature', 'humidity'])
            ->every(fn ($field) => ! $request->filled($field))) {
            throw ValidationException::withMessages([
                'payload' => 'Payload kosong: kirim minimal satu nilai sensor.',
            ]);
        }

        $validated = $request->validate([
            'sensor_type_id' => 'nullable|exists:sensor_types,id',
            'value' => 'nullable|numeric',
            'ph_value' => 'nullable|numeric|between:0,14',
            'tds_value' => 'nullable|numeric|between:0,10000',
            'temperature' => 'nullable|numeric|between:-10,60',
            'humidity' => 'nullable|numeric|between:0,100',
            'recorded_at' => 'nullable|date',
        ]);

        $recordedAt = isset($validated['recorded_at'])
            ? Carbon::parse($validated['recorded_at'])
            : now();

        if ($recordedAt->utcOffset() !== 0) {
            throw ValidationException::withMessages([
                'recorded_at' => 'Timestamp harus UTC (akhiran Z atau +00:00).',
            ]);
        }
        if ($recordedAt->greaterThan(now()->addMinutes(5))) {
            throw ValidationException::withMessages([
                'recorded_at' => 'Timestamp tidak boleh lebih dari 5 menit ke depan.',
            ]);
        }
        if ($recordedAt->lessThan(now()->subDays(7))) {
            throw ValidationException::withMessages([
                'recorded_at' => 'Timestamp lebih dari 7 hari ke belakang.',
            ]);
        }

        $validated['recorded_at'] = $recordedAt;
        $validated['device_id'] = $device->id;

        // Retry dengan recorded_at identik = kiriman yang sama (idempoten).
        // recorded_at sama tetapi nilai berbeda = konflik, bukan data baru.
        $existing = SensorReading::where('device_id', $device->id)
            ->where('recorded_at', $recordedAt)
            ->first();

        if ($existing) {
            if (! $this->samePayload($existing, $validated)) {
                return response()->json([
                    'message' => 'Timestamp sudah dipakai dengan nilai berbeda.',
                    'reading_id' => $existing->id,
                ], 409);
            }

            // Retry sah = perangkat masih hidup.
            $device->update(['status' => 'online', 'last_seen' => now()]);

            return response()->json($existing->load('device'), 200);
        }

        $reading = SensorReading::create($validated);

        // Data masuk = perangkat hidup; tanpa ini status/last_seen tidak pernah berubah.
        $device->update(['status' => 'online', 'last_seen' => now()]);

        // Stored first, then evaluated: a notification failure never blocks the reading.
        $sensorNotifications->handle($reading);

        return response()->json($reading->load('device'), 201);
    }

    /** Bandingkan nilai yang dikirim dengan baris tersimpan; null = tidak dikirim. */
    private function samePayload(SensorReading $reading, array $payload): bool
    {
        foreach (['sensor_type_id', 'value', 'ph_value', 'tds_value', 'temperature', 'humidity'] as $field) {
            $incoming = $payload[$field] ?? null;
            $stored = $reading->{$field};

            if ($incoming === null && $stored === null) {
                continue;
            }
            if ($field === 'sensor_type_id') {
                if ((int) $incoming !== (int) $stored) {
                    return false;
                }

                continue;
            }
            if ($incoming === null || $stored === null || (float) $incoming !== (float) $stored) {
                return false;
            }
        }

        return true;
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
            'tds_value' => 'nullable|numeric|between:0,10000',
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