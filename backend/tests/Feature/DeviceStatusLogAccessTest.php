<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\DeviceStatusLog;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DeviceStatusLogAccessTest extends TestCase
{
    use RefreshDatabase;

    private User $ownerA;

    private User $ownerB;

    private Device $deviceA;

    private Device $deviceB;

    private DeviceStatusLog $logA;

    protected function setUp(): void
    {
        parent::setUp();

        $this->ownerA = User::factory()->create();
        $this->ownerB = User::factory()->create();

        $this->deviceA = Device::create([
            'user_id' => $this->ownerA->id,
            'name' => 'ESP32-A',
            'status' => 'online',
        ]);
        $this->deviceB = Device::create([
            'user_id' => $this->ownerB->id,
            'name' => 'ESP32-B',
            'status' => 'online',
        ]);

        $this->logA = $this->logFor($this->deviceA, [
            'status' => 'command_sent',
            'command' => 'pompa_on',
            'parameters' => ['pump' => 'on'],
            'initiated_by' => 'user',
            'logged_at' => now()->subMinutes(5),
        ]);

        $this->logFor($this->deviceB, [
            'status' => 'command_sent',
            'command' => 'pompa_off',
            'parameters' => ['pump' => 'off'],
            'initiated_by' => 'user',
            'logged_at' => now()->subMinutes(10),
        ]);
    }

    /** logged_at tidak mass-assignable, jadi diisi lewat forceFill. */
    private function logFor(Device $device, array $attributes): DeviceStatusLog
    {
        $loggedAt = $attributes['logged_at'];
        unset($attributes['logged_at']);

        $log = DeviceStatusLog::create($attributes + ['device_id' => $device->id]);
        $log->forceFill(['logged_at' => $loggedAt])->save();

        return $log->refresh();
    }

    public function test_status_log_list_requires_authentication(): void
    {
        $this->getJson('/api/device-status-logs')->assertUnauthorized();
    }

    public function test_owner_only_sees_logs_of_own_devices(): void
    {
        $logsA = $this->actingAs($this->ownerA, 'sanctum')
            ->getJson('/api/device-status-logs')
            ->assertOk()
            ->json();

        $this->assertCount(1, $logsA);
        $this->assertSame($this->deviceA->id, $logsA[0]['device_id']);

        $logsB = $this->actingAs($this->ownerB, 'sanctum')
            ->getJson('/api/device-status-logs')
            ->assertOk()
            ->json();

        $this->assertCount(1, $logsB);
        $this->assertSame($this->deviceB->id, $logsB[0]['device_id']);
    }

    public function test_device_id_filter_cannot_read_foreign_logs(): void
    {
        $this->actingAs($this->ownerA, 'sanctum')
            ->getJson('/api/device-status-logs?device_id='.$this->deviceB->id)
            ->assertOk()
            ->assertExactJson([]);
    }

    public function test_device_id_filter_returns_only_own_device_logs(): void
    {
        $logs = $this->actingAs($this->ownerA, 'sanctum')
            ->getJson('/api/device-status-logs?device_id='.$this->deviceA->id)
            ->assertOk()
            ->json();

        $this->assertCount(1, $logs);
        $this->assertSame($this->logA->id, $logs[0]['id']);
    }

    public function test_unknown_device_filter_returns_empty_list(): void
    {
        $this->actingAs($this->ownerA, 'sanctum')
            ->getJson('/api/device-status-logs?device_id=999999')
            ->assertOk()
            ->assertExactJson([]);
    }

    public function test_command_and_parameters_keep_their_previous_format(): void
    {
        $log = $this->actingAs($this->ownerA, 'sanctum')
            ->getJson('/api/device-status-logs')
            ->assertOk()
            ->assertJsonPath('0.command', 'pompa_on')
            ->assertJsonPath('0.parameters.pump', 'on')
            ->assertJsonPath('0.initiated_by', 'user')
            ->assertJsonPath('0.status', 'command_sent')
            ->json()[0];

        foreach (['id', 'device_id', 'status', 'message', 'command', 'parameters',
            'initiated_by', 'logged_at', 'created_at', 'updated_at'] as $field) {
            $this->assertArrayHasKey($field, $log);
        }

        $this->assertArrayNotHasKey('device', $log);
        $this->assertStringNotContainsString($this->ownerB->email, json_encode($log));
    }

    public function test_logs_are_returned_newest_first(): void
    {
        $this->logFor($this->deviceA, [
            'status' => 'online',
            'logged_at' => now(),
        ]);

        $logs = $this->actingAs($this->ownerA, 'sanctum')
            ->getJson('/api/device-status-logs')
            ->assertOk()
            ->json();

        $this->assertSame('online', $logs[0]['status']);
        $this->assertCount(2, $logs);
    }
}
