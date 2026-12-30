<?php

namespace App\Http\Controllers;

use App\Models\Device;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class DeviceController extends Controller
{
    /** Perangkat milik pengguna yang sedang login (email pemilik tidak ikut). */
    public function index(Request $request)
    {
        $devices = Device::where('user_id', $request->user()->id)->get();
        return response()->json($devices);
    }

    /** Store a newly created resource in storage. */
    public function store(Request $request)
    {
        $user = $request->user();
        if (!$user) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $validated = $request->validate([
            'name' => 'required|string',
            'type' => 'required|string',
            'ip_address' => 'nullable|ip',
            'port' => 'nullable|integer',
        ]);

        $device = Device::create(array_merge($validated, ['user_id' => $user->id]));
        return response()->json($device, 201);
    }

    /** Detail perangkat milik sendiri; milik orang lain -> 404. */
    public function show(Request $request, string $id)
    {
        $device = Device::where('user_id', $request->user()->id)->findOrFail($id);
        return response()->json($device);
    }

    /** Update the specified resource in storage. */
    public function update(Request $request, string $id)
    {
        $user = $request->user();
        if (!$user) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $device = Device::findOrFail($id);

        // Check ownership
        if ($device->user_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $validated = $request->validate([
            'name' => 'sometimes|required|string|max:80',
            'status' => 'sometimes|required|in:online,offline,error',
            'ip_address' => 'sometimes|nullable|ip',
            'port' => 'sometimes|nullable|integer',
        ]);

        $device->update($validated);
        return response()->json($device);
    }

    /** Remove the specified resource from storage. */
    public function destroy(Request $request, string $id)
    {
        $user = $request->user();
        if (!$user) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $device = Device::findOrFail($id);

        // Check ownership
        if ($device->user_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $device->delete();
        return response()->json(['message' => 'Deleted']);
    }

    /** Send control command to device. */
    public function control(Request $request, string $id)
    {
        $user = $request->user();
        if (!$user) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $device = Device::findOrFail($id);

        // Check ownership
        if ($device->user_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $validated = $request->validate([
            'command' => 'required|string|in:mati,pompa_on,pompa_off,nutrisi_on,nutrisi_off,peringatan,status_refresh',
            'parameters' => 'sometimes|array',
        ]);

        // Masuk antrean: perangkat yang mengambil dan mengakui, bukan server.
        $log = $device->statusLog()->create([
            'command' => $validated['command'],
            'parameters' => $validated['parameters'] ?? [], // cast 'array' pada model yang meng-encode JSON
            'initiated_by' => 'user',
            'status' => 'pending',
            'expires_at' => now()->addMinutes(\App\Http\Controllers\DeviceApiController::COMMAND_TTL_MINUTES),
        ]);

        return response()->json([
            'message' => 'Perintah masuk antrean. Relay belum berubah sampai perangkat mengambil dan mengakui perintah.',
            'command' => $validated['command'],
            'device_id' => $device->id,
            'command_id' => $log->id,
            'status' => 'pending',
            'expires_at' => $log->expires_at->toIso8601String(),
        ], 202);
    }
}