<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Status online hanya dari aktivitas sah; perangkat yang berhenti heartbeat
 * diturunkan offline oleh `devices:mark-offline` (ambang 5 menit).
 */
class DeviceOfflineTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;

    protected function setUp(): void
    {
        parent::setUp();

        $this->owner = User::factory()->create();
    }

    private function device(array $attributes = []): Device
    {
        return Device::create(array_merge([
            'user_id' => $this->owner->id,
            'name' => 'ESP32-Offline',
        ], $attributes));
    }

    public function test_device_without_recent_heartbeat_becomes_offline(): void
    {
        $stale = $this->device(['status' => 'online', 'last_seen' => now()->subMinutes(6)]);

        $this->artisan('devices:mark-offline')->assertSuccessful();

        $this->assertSame('offline', $stale->fresh()->status);
    }

    public function test_device_with_recent_heartbeat_stays_online(): void
    {
        $fresh = $this->device(['status' => 'online', 'last_seen' => now()->subMinutes(1)]);

        $this->artisan('devices:mark-offline')->assertSuccessful();

        $this->assertSame('online', $fresh->fresh()->status);
    }

    public function test_online_device_without_last_seen_is_not_trusted(): void
    {
        $ghost = $this->device(['status' => 'online', 'last_seen' => null]);

        $this->artisan('devices:mark-offline')->assertSuccessful();

        $this->assertSame('offline', $ghost->fresh()->status);
    }

    public function test_offline_device_returns_online_after_heartbeat(): void
    {
        $device = $this->device(['status' => 'offline', 'last_seen' => now()->subHour()]);

        $this->withHeader('X-Device-Key', $device->issueApiKey())
            ->postJson('/api/device/heartbeat')
            ->assertOk();

        $this->assertSame('online', $device->fresh()->status);
    }

    public function test_invalid_key_does_not_mark_device_online(): void
    {
        $device = $this->device(['status' => 'offline']);

        $this->withHeader('X-Device-Key', 'dev_salah')
            ->postJson('/api/device/heartbeat')
            ->assertUnauthorized();

        $this->assertSame('offline', $device->fresh()->status);
    }

    public function test_invalid_payload_does_not_mark_device_online(): void
    {
        $device = $this->device(['status' => 'offline']);

        $this->withHeader('X-Device-Key', $device->issueApiKey())
            ->postJson('/api/sensor-readings', [])
            ->assertStatus(422);

        $this->assertSame('offline', $device->fresh()->status);
    }
}
