<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\SensorReading;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Validasi payload ingest: kosong, field asing, tipe/rentang, timestamp UTC,
 * serta aturan idempotensi vs konflik.
 */
class SensorPayloadValidationTest extends TestCase
{
    use RefreshDatabase;

    private Device $device;

    private string $key;

    protected function setUp(): void
    {
        parent::setUp();

        $user = User::factory()->create();
        $this->device = Device::create([
            'user_id' => $user->id,
            'name' => 'ESP32-Validasi',
            'status' => 'offline',
        ]);
        $this->key = $this->device->issueApiKey();
    }

    private function kirim(array $body)
    {
        return $this->withHeader('X-Device-Key', $this->key)
            ->postJson('/api/sensor-readings', $body);
    }

    public function test_empty_payload_is_rejected(): void
    {
        $this->kirim(['device_id' => $this->device->id])
            ->assertStatus(422)
            ->assertJsonValidationErrors('payload');

        $this->assertSame(0, SensorReading::count());
    }

    public function test_null_values_count_as_empty_payload(): void
    {
        $this->kirim(['ph_value' => null, 'tds_value' => null])
            ->assertStatus(422);

        $this->assertSame(0, SensorReading::count());
    }

    public function test_unknown_field_is_rejected(): void
    {
        $this->kirim(['ph_value' => 6.4, 'kelembapan' => 60])
            ->assertStatus(422)
            ->assertJsonValidationErrors('payload');
    }

    public function test_non_numeric_and_out_of_range_values_are_rejected(): void
    {
        $this->kirim(['ph_value' => 'enam'])->assertStatus(422);
        $this->kirim(['ph_value' => 15])->assertStatus(422);
        $this->kirim(['temperature' => 99])->assertStatus(422);
        $this->kirim(['humidity' => -1])->assertStatus(422);

        $this->assertSame(0, SensorReading::count());
    }

    public function test_non_utc_timestamp_is_rejected(): void
    {
        $this->kirim(['ph_value' => 6.4, 'recorded_at' => '2026-12-14T10:00:00+07:00'])
            ->assertStatus(422)
            ->assertJsonValidationErrors('recorded_at');
    }

    public function test_future_timestamp_beyond_skew_is_rejected(): void
    {
        $this->kirim(['ph_value' => 6.4, 'recorded_at' => now()->addMinutes(10)->toIso8601String()])
            ->assertStatus(422)
            ->assertJsonValidationErrors('recorded_at');
    }

    public function test_timestamp_older_than_retention_is_rejected(): void
    {
        $this->kirim(['ph_value' => 6.4, 'recorded_at' => now()->subDays(8)->toIso8601String()])
            ->assertStatus(422)
            ->assertJsonValidationErrors('recorded_at');

        $this->assertSame(0, SensorReading::count());
    }

    public function test_missing_timestamp_defaults_to_server_now_and_marks_online(): void
    {
        $this->kirim(['ph_value' => 6.4])->assertCreated();

        $reading = SensorReading::sole();
        $this->assertEqualsWithDelta(now()->timestamp, $reading->recorded_at->timestamp, 5);
        $this->assertSame('online', $this->device->fresh()->status);
    }

    public function test_identical_retry_is_idempotent(): void
    {
        $body = ['ph_value' => 6.4, 'temperature' => 27, 'recorded_at' => now()->subMinute()->toIso8601String()];

        $this->kirim($body)->assertCreated();
        $this->kirim($body)->assertOk();

        $this->assertSame(1, SensorReading::count());
    }

    public function test_same_timestamp_with_different_values_is_a_conflict(): void
    {
        $at = now()->subMinute()->toIso8601String();

        $this->kirim(['ph_value' => 6.4, 'recorded_at' => $at])->assertCreated();
        $this->kirim(['ph_value' => 6.9, 'recorded_at' => $at])
            ->assertStatus(409)
            ->assertJsonPath('message', 'Timestamp sudah dipakai dengan nilai berbeda.');

        $this->assertSame(1, SensorReading::count());
        $this->assertEqualsWithDelta(6.4, (float) SensorReading::sole()->ph_value, 0.001);
    }

    public function test_conflict_does_not_mark_device_online(): void
    {
        $at = now()->subMinute()->toIso8601String();
        $this->kirim(['ph_value' => 6.4, 'recorded_at' => $at])->assertCreated();
        Device::whereKey($this->device->id)->update(['status' => 'offline']);

        $this->kirim(['ph_value' => 1.0, 'recorded_at' => $at])->assertStatus(409);

        $this->assertSame('offline', $this->device->fresh()->status);
    }
}
