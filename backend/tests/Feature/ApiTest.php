<?php

namespace Tests\Feature;

use App\Models\Device;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_device_list_requires_authentication(): void
    {
        $this->getJson('/api/devices')->assertUnauthorized();
    }

    public function test_device_list_is_empty_for_authenticated_user_without_hardware(): void
    {
        $this->actingAs(\App\Models\User::factory()->create(), 'sanctum')
            ->getJson('/api/devices')
            ->assertOk()
            ->assertExactJson([]);
    }

    public function test_sensor_reading_list_requires_authentication(): void
    {
        $this->getJson('/api/sensor-readings')->assertUnauthorized();
    }

    public function test_esp32_can_post_reading_and_it_is_returned_newest_first(): void
    {
        $user = \App\Models\User::factory()->create();
        $device = Device::create(['user_id' => $user->id, 'name' => 'ESP32-1', 'status' => 'online', 'ip_address' => '192.168.1.10']);
        $key = $device->issueApiKey();

        $this->withHeader('X-Device-Key', $key)->postJson('/api/sensor-readings', [
            'device_id' => $device->id,
            'recorded_at' => now()->subMinute()->toIso8601String(),
            'ph_value' => 6.42,
            'tds_value' => 780.5,
            'temperature' => 27.3,
        ])->assertCreated();

        $this->withHeader('X-Device-Key', $key)->postJson('/api/sensor-readings', [
            'device_id' => $device->id,
            'ph_value' => 6.51,
        ])->assertCreated();

        $rows = $this->actingAs($user, 'sanctum')
            ->getJson('/api/sensor-readings?device_id='.$device->id.'&limit=1')
            ->assertOk()
            ->json();

        $this->assertCount(1, $rows);
        $this->assertEquals(6.51, (float) $rows[0]['ph_value']);
    }

    public function test_reading_post_without_device_key_is_rejected(): void
    {
        $user = \App\Models\User::factory()->create();
        $device = Device::create(['user_id' => $user->id, 'name' => 'ESP32-1']);

        $this->postJson('/api/sensor-readings', ['device_id' => $device->id, 'ph_value' => 6.4])
            ->assertUnauthorized();
    }

    public function test_read_only_endpoints_answer_without_hardware(): void
    {
        $this->getJson('/api/sensor-types')->assertOk()->assertExactJson([]);
        $this->getJson('/api/notifications')->assertUnauthorized();
        $this->getJson('/api/device-status-logs')->assertUnauthorized();
        $this->getJson('/api/settings')->assertOk()->assertExactJson([]);
    }

    public function test_missing_setting_returns_404_and_user_returns_401(): void
    {
        $this->getJson('/api/settings/app.timezone')->assertNotFound();
        $this->getJson('/api/user')->assertUnauthorized();
    }
}
