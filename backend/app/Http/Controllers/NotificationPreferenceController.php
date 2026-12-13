<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\NotificationPreference;

/**
 * Preferensi notifikasi milik pengguna yang sedang login.
 * Selalu terikat pada `user_id` dari token, bukan dari isi body.
 */
class NotificationPreferenceController extends Controller
{
    public function show(Request $request)
    {
        return response()->json($this->owned($request->user()->id));
    }

    public function update(Request $request)
    {
        $data = $request->validate([
            'sensor_alert' => ['sometimes', 'boolean'],
            'device_offline' => ['sometimes', 'boolean'],
            'schedule_reminder' => ['sometimes', 'boolean'],
            'tips' => ['sometimes', 'boolean'],
            'quiet_hours' => ['sometimes', 'boolean'],
            'quiet_start' => ['sometimes', 'date_format:H:i'],
            'quiet_end' => ['sometimes', 'date_format:H:i'],
        ]);

        // Jam tenang tidak masuk akal bila mulai dan selesai sama.
        $pref = $this->owned($request->user()->id);
        $mulai = $data['quiet_start'] ?? substr((string) $pref->quiet_start, 0, 5);
        $selesai = $data['quiet_end'] ?? substr((string) $pref->quiet_end, 0, 5);
        if (($data['quiet_hours'] ?? $pref->quiet_hours) && $mulai === $selesai) {
            return response()->json([
                'message' => 'Jam tenang tidak boleh mulai dan selesai pada jam yang sama.',
                'errors' => ['quiet_end' => ['Jam tenang tidak boleh sama dengan jam mulai.']],
            ], 422);
        }

        foreach (['quiet_start', 'quiet_end'] as $kolom) {
            if (isset($data[$kolom])) {
                $data[$kolom] .= ':00';
            }
        }

        $pref->fill($data)->save();

        return response()->json($pref->fresh());
    }

    private function owned(int $userId): NotificationPreference
    {
        return NotificationPreference::firstOrCreate(
            ['user_id' => $userId],
            NotificationPreference::defaults($userId)->getAttributes(),
        );
    }
}
