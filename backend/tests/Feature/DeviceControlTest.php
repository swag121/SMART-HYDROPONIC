<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\DeviceStatusLog;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DeviceControlTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;

    private Device $device;

    protected function setUp(): void
    {
        parent::setUp();

        $this->owner = User::factory()->create();
        $this->device = Device::create([
            'user_id' => $this->owner->id,
            'name' => 'ESP32-1',
            'status' => 'online',
        ]);
    }

    public function test_control_requires_authentication(): void
    {
        $this->postJson('/api/devices/'.$this->device->id.'/control', ['command' => 'pompa_on'])
            ->assertUnauthorized();

        $this->assertSame(0, DeviceStatusLog::count());
    }

    public function test_owner_command_is_queued_as_pending(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/devices/'.$this->device->id.'/control', [
                'command' => 'pompa_on',
                'parameters' => ['duration_seconds' => 60],
            ])
            ->assertStatus(202)
            ->assertJsonPath('command', 'pompa_on')
            ->assertJsonPath('device_id', $this->device->id)
            ->assertJsonPath('status', 'pending');

        $log = DeviceStatusLog::sole();
        $this->assertSame($this->device->id, $log->device_id);
        $this->assertSame('pompa_on', $log->command);
        $this->assertSame(['duration_seconds' => 60], $log->parameters);
        $this->assertSame('user', $log->initiated_by);
        $this->assertSame('pending', $log->status);
        $this->assertNotNull($log->expires_at);
    }

    public function test_other_user_cannot_control_device(): void
    {
        $intruder = User::factory()->create();

        $this->actingAs($intruder, 'sanctum')
            ->postJson('/api/devices/'.$this->device->id.'/control', ['command' => 'pompa_off'])
            ->assertForbidden();

        $this->assertSame(0, DeviceStatusLog::count());
    }

    public function test_invalid_command_is_rejected_and_not_logged(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/devices/'.$this->device->id.'/control', ['command' => 'reboot'])
            ->assertStatus(422)
            ->assertJsonValidationErrors('command');

        $this->assertSame(0, DeviceStatusLog::count());
    }

    public function test_nutrisi_commands_are_queued(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/devices/'.$this->device->id.'/control', ['command' => 'nutrisi_on'])
            ->assertStatus(202)
            ->assertJsonPath('command', 'nutrisi_on');

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/devices/'.$this->device->id.'/control', ['command' => 'nutrisi_off'])
            ->assertStatus(202)
            ->assertJsonPath('command', 'nutrisi_off');

        $this->assertSame(2, DeviceStatusLog::count());
    }
}
