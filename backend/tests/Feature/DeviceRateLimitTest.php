<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Batas per perangkat: ingest 30/menit, heartbeat 12/menit, polling 60/menit.
 * Angka harus tetap longgar untuk interval wajar (kirim 30-60 dtk, heartbeat
 * 60 dtk, polling perintah 5-10 dtk).
 */
class DeviceRateLimitTest extends TestCase
{
    use RefreshDatabase;

    private Device $device;

    private string $key;

    protected function setUp(): void
    {
        parent::setUp();

        $user = User::factory()->create();
        $this->device = Device::create(['user_id' => $user->id, 'name' => 'ESP32-RL']);
        $this->key = $this->device->issueApiKey();
    }

    private function ingest(array $body, ?string $key = null)
    {
        return $this->withHeader('X-Device-Key', $key ?? $this->key)
            ->postJson('/api/sensor-readings', $body);
    }

    public function test_ingest_allows_thirty_per_minute_then_rejects(): void
    {
        for ($i = 0; $i < 30; $i++) {
            $this->ingest([
                'ph_value' => 6.0,
                'recorded_at' => now()->subSeconds(120 + $i)->toIso8601String(),
            ])->assertCreated();
        }

        $this->ingest(['ph_value' => 6.0, 'recorded_at' => now()->subSeconds(60)->toIso8601String()])
            ->assertStatus(429);
    }

    public function test_rate_limit_is_per_device_not_per_ip(): void
    {
        for ($i = 0; $i < 30; $i++) {
            $this->ingest(['ph_value' => 6.0, 'recorded_at' => now()->subSeconds(200 + $i)->toIso8601String()]);
        }

        $other = Device::create(['user_id' => $this->device->user_id, 'name' => 'ESP32-RL-2']);
        $this->ingest(
            ['ph_value' => 6.1, 'recorded_at' => now()->subMinute()->toIso8601String()],
            $other->issueApiKey()
        )->assertCreated();
    }

    public function test_heartbeat_allows_twelve_per_minute_then_rejects(): void
    {
        for ($i = 0; $i < 12; $i++) {
            $this->withHeader('X-Device-Key', $this->key)
                ->postJson('/api/device/heartbeat')
                ->assertOk();
        }

        $this->withHeader('X-Device-Key', $this->key)
            ->postJson('/api/device/heartbeat')
            ->assertStatus(429);
    }

    public function test_command_poll_allows_sixty_per_minute_then_rejects(): void
    {
        for ($i = 0; $i < 60; $i++) {
            $this->withHeader('X-Device-Key', $this->key)
                ->getJson('/api/device/commands')
                ->assertOk();
        }

        $this->withHeader('X-Device-Key', $this->key)
            ->getJson('/api/device/commands')
            ->assertStatus(429);
    }
}
