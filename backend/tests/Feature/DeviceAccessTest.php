<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DeviceAccessTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;

    private User $other;

    private Device $device;

    private Device $otherDevice;

    protected function setUp(): void
    {
        parent::setUp();

        $this->owner = User::factory()->create();
        $this->other = User::factory()->create();
        $this->device = Device::create([
            'user_id' => $this->owner->id,
            'name' => 'ESP32-1',
            'type' => 'hydroponic',
            'status' => 'online',
            'ip_address' => '192.168.1.10',
        ]);
        $this->otherDevice = Device::create([
            'user_id' => $this->other->id,
            'name' => 'ESP32-2',
            'status' => 'offline',
        ]);
    }

    public function test_device_list_requires_authentication(): void
    {
        $this->getJson('/api/devices')->assertUnauthorized();
    }

    /** Tombol "Simpan Nama" mengirim {name}; dulu divalidasi keluar dan tidak tersimpan. */
    public function test_owner_can_rename_device(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->putJson('/api/devices/'.$this->device->id, ['name' => 'Kebun Belakang'])
            ->assertOk()
            ->assertJsonPath('name', 'Kebun Belakang');

        $this->assertSame('Kebun Belakang', $this->device->fresh()->name);
    }

    public function test_rename_rejects_empty_and_too_long_names(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->putJson('/api/devices/'.$this->device->id, ['name' => ''])
            ->assertUnprocessable();

        $this->actingAs($this->owner, 'sanctum')
            ->putJson('/api/devices/'.$this->device->id, ['name' => str_repeat('a', 81)])
            ->assertUnprocessable();

        $this->assertSame('ESP32-1', $this->device->fresh()->name);
    }

    public function test_stranger_cannot_rename_device(): void
    {
        $this->actingAs($this->other, 'sanctum')
            ->putJson('/api/devices/'.$this->device->id, ['name' => 'Diretas'])
            ->assertForbidden();

        $this->assertSame('ESP32-1', $this->device->fresh()->name);
    }

    public function test_device_detail_requires_authentication(): void
    {
        $this->getJson('/api/devices/'.$this->device->id)->assertUnauthorized();
    }

    public function test_owner_only_receives_own_devices(): void
    {
        $ids = collect(
            $this->actingAs($this->owner, 'sanctum')->getJson('/api/devices')->assertOk()->json()
        )->pluck('id');

        $this->assertSame([$this->device->id], $ids->all());

        $otherIds = collect(
            $this->actingAs($this->other, 'sanctum')->getJson('/api/devices')->assertOk()->json()
        )->pluck('id');

        $this->assertSame([$this->otherDevice->id], $otherIds->all());
    }

    public function test_user_without_devices_gets_empty_list(): void
    {
        $newcomer = User::factory()->create();

        $this->actingAs($newcomer, 'sanctum')
            ->getJson('/api/devices')
            ->assertOk()
            ->assertExactJson([]);
    }

    public function test_owner_can_read_own_device_detail(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/devices/'.$this->device->id)
            ->assertOk()
            ->assertJsonPath('id', $this->device->id)
            ->assertJsonPath('name', 'ESP32-1')
            ->assertJsonPath('status', 'online')
            ->assertJsonPath('ip_address', '192.168.1.10');
    }

    public function test_other_user_gets_404_for_device_detail(): void
    {
        $this->actingAs($this->other, 'sanctum')
            ->getJson('/api/devices/'.$this->device->id)
            ->assertNotFound();
    }

    public function test_device_response_does_not_leak_owner_email(): void
    {
        $body = $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/devices/'.$this->device->id)
            ->assertOk()
            ->json();

        $this->assertArrayNotHasKey('user', $body);
        $this->assertStringNotContainsString($this->owner->email, json_encode($body));

        $listBody = json_encode(
            $this->actingAs($this->owner, 'sanctum')->getJson('/api/devices')->json()
        );

        $this->assertStringNotContainsString($this->owner->email, $listBody);
        $this->assertStringNotContainsString('password', $listBody);
    }

    public function test_device_payload_keeps_the_fields_flutter_uses(): void
    {
        $device = $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/devices')
            ->assertOk()
            ->json()[0];

        foreach (['id', 'name', 'type', 'status', 'last_seen', 'ip_address'] as $field) {
            $this->assertArrayHasKey($field, $device);
        }
    }
}
