<?php

namespace App\Services;

use App\Models\Device;
use App\Models\Notification;
use App\Models\SensorReading;
use App\Models\Setting;
use Illuminate\Support\Facades\Log;

/**
 * Turns a stored ESP32 reading into an in-app notification (and a push)
 * when it crosses a configured sensor threshold.
 *
 * Thresholds live in the existing `settings` table with the keys the Flutter
 * sensor settings screen already uses: sensor.ph.min/max, sensor.tds.min/max,
 * sensor.temp.min/max. A missing bound means "do not check that side".
 */
class SensorNotificationService
{
    /** sensor key => [reading column, min setting key, max setting key, label, unit] */
    private const SENSORS = [
        'ph' => ['ph_value', 'sensor.ph.min', 'sensor.ph.max', 'pH air', ''],
        'tds' => ['tds_value', 'sensor.tds.min', 'sensor.tds.max', 'TDS/nutrisi', ' ppm'],
        'temperature' => ['temperature', 'sensor.temp.min', 'sensor.temp.max', 'Suhu air', ' °C'],
    ];

    public function __construct(private readonly FcmService $fcm)
    {
    }

    /**
     * Evaluate a reading and notify the device owner. Never throws: a
     * notification problem must not break the ESP32 request or the stored data.
     */
    public function handle(SensorReading $reading): void
    {
        try {
            $this->evaluate($reading);
        } catch (\Throwable $e) {
            Log::error('Sensor notification evaluation failed', [
                'reading_id' => $reading->id,
                'error' => $e->getMessage(),
            ]);
        }
    }

    private function evaluate(SensorReading $reading): void
    {
        $device = $reading->device;

        if (! $device instanceof Device || ! $device->user_id) {
            return; // device without owner: nobody to notify
        }

        // Delayed readings are stored but must not raise an alert now.
        if ($reading->recorded_at && $reading->recorded_at->lt(now()->subMinutes((int) config('notifications.stale_after_minutes', 15)))) {
            return;
        }

        $limits = Setting::whereIn('key', $this->thresholdKeys())->pluck('value', 'key');

        // Edge detection: compare with the device's immediately previous row.
        $previous = SensorReading::where('device_id', $device->id)
            ->where('id', '<', $reading->id)
            ->orderByDesc('id')
            ->first();

        foreach (self::SENSORS as $sensor => [$column, $minKey, $maxKey, $label, $unit]) {
            $raw = $reading->{$column};

            if (! is_numeric($raw)) {
                continue;
            }

            $value = (float) $raw;
            $min = $this->number($limits[$minKey] ?? null);
            $max = $this->number($limits[$maxKey] ?? null);

            $condition = $this->condition($value, $min, $max);

            if ($condition === null) {
                continue; // normal, or no threshold configured
            }

            // Same condition as the previous reading: it is the same event, not a new one.
            if ($previous && is_numeric($previous->{$column})
                && $this->condition((float) $previous->{$column}, $min, $max) === $condition) {
                continue;
            }

            $alertKey = $sensor.'.'.$condition;

            if ($this->recentlyNotified($device, $alertKey)) {
                continue; // flapping around the threshold
            }

            $this->notify($device, $alertKey, $label, $unit, $value, $min, $max, $condition);
        }
    }

    private function condition(float $value, ?float $min, ?float $max): ?string
    {
        if ($min !== null && $value < $min) {
            return 'low';
        }

        if ($max !== null && $value > $max) {
            return 'high';
        }

        return null;
    }

    private function notify(
        Device $device,
        string $alertKey,
        string $label,
        string $unit,
        float $value,
        ?float $min,
        ?float $max,
        string $condition
    ): void {
        $bound = $condition === 'high' ? $max : $min;
        $message = sprintf(
            '%s terukur %s%s, %s %s%s. Perangkat: %s.',
            $label,
            number_format($value, 2),
            $unit,
            $condition === 'high' ? 'di atas batas maksimum' : 'di bawah batas minimum',
            number_format((float) $bound, 2),
            $unit,
            $device->name
        );

        // MySQL first - this row is the in-app notification and survives any FCM failure.
        $notification = Notification::create([
            'user_id' => $device->user_id,
            'device_id' => $device->id,
            'alert_key' => $alertKey,
            'title' => $label.' terlalu '.($condition === 'high' ? 'tinggi' : 'rendah'),
            'message' => $message,
            'type' => 'warning',
        ]);

        $this->sendPush($notification, $device, $alertKey, $value);
    }

    private function sendPush(Notification $notification, Device $device, string $alertKey, float $value): void
    {
        try {
            $this->fcm->sendToUser(
                $device->user_id,
                $notification->title,
                $notification->message,
                [
                    'notification_id' => $notification->id,
                    'alert_key' => $alertKey,
                    'device_id' => $device->id,
                    'device_name' => $device->name,
                    'value' => $value,
                    'occurred_at' => optional($notification->created_at)->toIso8601String() ?? now()->toIso8601String(),
                ]
            );
        } catch (\Throwable $e) {
            Log::warning('FCM push failed, in-app notification kept', [
                'notification_id' => $notification->id,
                'error' => $e->getMessage(),
            ]);
        }
    }

    private function recentlyNotified(Device $device, string $alertKey): bool
    {
        return Notification::where('device_id', $device->id)
            ->where('alert_key', $alertKey)
            ->where('created_at', '>=', now()->subMinutes((int) config('notifications.cooldown_minutes', 10)))
            ->exists();
    }

    private function number(mixed $value): ?float
    {
        return is_numeric($value) ? (float) $value : null;
    }

    /** @return list<string> */
    private function thresholdKeys(): array
    {
        $keys = [];

        foreach (self::SENSORS as [, $minKey, $maxKey]) {
            $keys[] = $minKey;
            $keys[] = $maxKey;
        }

        return $keys;
    }
}
