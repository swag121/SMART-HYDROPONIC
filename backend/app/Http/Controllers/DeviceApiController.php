<?php

namespace App\Http\Controllers;

use App\Models\Device;
use App\Models\DeviceStatusLog;
use Illuminate\Http\Request;

/**
 * API untuk perangkat ESP32. Semua rute memakai middleware device.auth,
 * jadi perangkat hanya bisa melihat datanya sendiri.
 */
class DeviceApiController extends Controller
{
    /** Perintah dianggap basi setelah 5 menit; firmware wajib cek expires_at. */
    public const COMMAND_TTL_MINUTES = 5;

    private function device(Request $request): Device
    {
        return $request->attributes->get('authenticated_device');
    }

    /** Identitas perangkat yang sedang terautentikasi. */
    public function me(Request $request)
    {
        $device = $this->device($request);

        return response()->json([
            'id' => $device->id,
            'name' => $device->name,
            'status' => $device->status,
            'last_seen' => $device->last_seen?->toIso8601String(),
            'server_time' => now()->toIso8601String(),
        ]);
    }

    /** Heartbeat: satu-satunya cara perangkat menyatakan dirinya hidup. */
    public function heartbeat(Request $request)
    {
        $device = $this->device($request);
        $device->update(['status' => 'online', 'last_seen' => now()]);

        return response()->json([
            'status' => 'online',
            'server_time' => now()->toIso8601String(),
            'next_heartbeat_seconds' => 60,
        ]);
    }

    /** Konfigurasi yang relevan: ambang sensor milik perangkat ini saja. */
    public function config(Request $request)
    {
        $device = $this->device($request);

        return response()->json([
            'device' => ['id' => $device->id, 'name' => $device->name],
            'thresholds' => $device->sensorSettings()
                ->get(['sensor', 'min_value', 'max_value'])
                ->map(fn ($row) => [
                    'sensor' => $row->sensor,
                    'min' => $row->min_value,
                    'max' => $row->max_value,
                ]),
            'server_time' => now()->toIso8601String(),
        ]);
    }

    /** Jadwal pompa aktif milik perangkat ini. */
    public function schedules(Request $request)
    {
        $device = $this->device($request);

        return response()->json(
            $device->schedules()
                ->where('is_active', true)
                ->get(['id', 'name', 'cron_expression', 'duration_minutes'])
        );
    }

    /** Ambil perintah pending; kiriman ulang tidak menggandakan perintah. */
    public function commands(Request $request)
    {
        $device = $this->device($request);

        $this->expireStaleCommands($device);

        return response()->json(
            $device->statusLog()
                ->where('status', 'pending')
                ->orderBy('id')
                ->get(['id', 'command', 'parameters', 'created_at', 'expires_at'])
        );
    }

    /** Acknowledgment perangkat: pending -> acknowledged|failed (idempoten). */
    public function acknowledge(Request $request, string $id)
    {
        $device = $this->device($request);
        $command = $device->statusLog()->findOrFail($id);

        $validated = $request->validate([
            'status' => 'required|in:acknowledged,failed',
            'message' => 'nullable|string|max:255',
        ]);

        $this->expireStaleCommands($device);
        $command->refresh();

        // Ack ulang setelah status final: jangan eksekusi/ubah apa pun lagi.
        if ($command->status !== 'pending') {
            return response()->json([
                'id' => $command->id,
                'status' => $command->status,
                'already_processed' => true,
            ]);
        }

        $command->update([
            'status' => $validated['status'],
            'message' => $validated['message'] ?? null,
            'acknowledged_at' => now(),
        ]);

        $device->update(['last_seen' => now(), 'status' => 'online']);

        return response()->json([
            'id' => $command->id,
            'status' => $command->status,
            'already_processed' => false,
        ]);
    }

    private function expireStaleCommands(Device $device): void
    {
        $device->statusLog()
            ->where('status', 'pending')
            ->where('expires_at', '<', now())
            ->update(['status' => 'expired']);
    }
}
