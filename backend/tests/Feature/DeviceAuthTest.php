<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\DeviceStatusLog;
use App\Models\SensorReading;
use App\Models\SensorSetting;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Keamanan API perangkat: X-Device-Key, isolasi antar perangkat, idempotensi
 * ingest dan acknowledgment perintah.
 */
class DeviceAuthTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;

    private User $other;

    private Device $a;

    private Device $b;

    private string $keyA;

    private string $keyB;

    protected function setUp(): void
    {
        parent::setUp();

        $this->owner = User::factory()->create();
        $this->other = User::factory()->create();
        $this->a = Device::create(['user_id' => $this->owner->id, 'name' => 'ESP32-A', 'status' => 'offline']);
        $this->b = Device::create(['user_id' => $this->other->id, 'name' => 'ESP32-B', 'status' => 'offline']);
        $this->keyA = $this->a->issueApiKey();
        $this->keyB = $this->b->issueApiKey();
    }

    private function ingest(string $key, array $body)
    {
        return $this->withHeader('X-Device-Key', $key)->postJson('/api/sensor-readings', $body);
    }

    public function test_ingest_without_device_key_is_rejected(): void
    {
        $this->postJson('/api/sensor-readings', ['device_id' => $this->a->id, 'ph_value' => 6.4])
            ->assertUnauthorized()
            ->assertJsonPath('message', 'Kredensial perangkat tidak valid.');

        $this->assertSame(0, SensorReading::count());
    }

    public function test_ingest_with_wrong_key_is_rejected(): void
    {
        $this->ingest('dev_salah', ['device_id' => $this->a->id, 'ph_value' => 6.4])
            ->assertUnauthorized();

        $this->assertSame(0, SensorReading::count());
    }

    public function test_revoked_key_is_rejected(): void
    {
        $this->a->revokeApiKey();

        $this->ingest($this->keyA, ['ph_value' => 6.4])->assertUnauthorized();
        $this->getJson('/api/device/config', ['X-Device-Key' => $this->keyA])->assertUnauthorized();
    }

    public function test_rotated_key_replaces_the_old_one(): void
    {
        $newKey = $this->a->issueApiKey();

        $this->ingest($this->keyA, ['ph_value' => 6.4])->assertUnauthorized();
        $this->ingest($newKey, ['ph_value' => 6.4])->assertCreated();
    }

    public function test_device_cannot_send_reading_as_another_device(): void
    {
        $this->ingest($this->keyA, ['device_id' => $this->b->id, 'ph_value' => 6.4])
            ->assertForbidden();

        $this->assertSame(0, SensorReading::count());
    }

    public function test_device_id_comes_from_the_key_not_the_body(): void
    {
        $this->ingest($this->keyA, ['ph_value' => 6.3])
            ->assertCreated()
            ->assertJsonPath('device_id', $this->a->id);

        $this->assertSame($this->a->id, SensorReading::first()->device_id);
    }

    public function test_retry_with_same_timestamp_does_not_duplicate_reading(): void
    {
        $at = now()->subMinute()->toIso8601String();

        $this->ingest($this->keyA, ['recorded_at' => $at, 'ph_value' => 6.4])->assertCreated();
        $this->ingest($this->keyA, ['recorded_at' => $at, 'ph_value' => 6.4])->assertOk();

        $this->assertSame(1, SensorReading::count());
    }

    public function test_heartbeat_marks_device_online(): void
    {
        $this->withHeader('X-Device-Key', $this->keyA)
            ->postJson('/api/device/heartbeat')
            ->assertOk()
            ->assertJsonPath('status', 'online');

        $this->a->refresh();
        $this->assertSame('online', $this->a->status);
        $this->assertNotNull($this->a->last_seen);
    }

    public function test_device_only_sees_its_own_config(): void
    {
        SensorSetting::create(['device_id' => $this->b->id, 'sensor' => 'ph', 'min_value' => 5, 'max_value' => 6]);

        $this->withHeader('X-Device-Key', $this->keyA)
            ->getJson('/api/device/config')
            ->assertOk()
            ->assertJsonCount(0, 'thresholds')
            ->assertJsonPath('device.id', $this->a->id);

        $this->withHeader('X-Device-Key', $this->keyB)
            ->getJson('/api/device/config')
            ->assertOk()
            ->assertJsonCount(1, 'thresholds')
            ->assertJsonPath('thresholds.0.sensor', 'ph');
    }

    public function test_device_only_sees_its_own_commands(): void
    {
        $commandB = $this->b->statusLog()->create([
            'command' => 'pompa_on',
            'parameters' => [],
            'initiated_by' => 'user',
            'status' => 'pending',
            'expires_at' => now()->addMinutes(5),
        ]);

        $rows = $this->withHeader('X-Device-Key', $this->keyA)
            ->getJson('/api/device/commands')
            ->assertOk()
            ->json();
        $this->assertCount(0, $rows);

        $this->withHeader('X-Device-Key', $this->keyA)
            ->postJson("/api/device/commands/{$commandB->id}/ack", ['status' => 'acknowledged'])
            ->assertNotFound();

        $this->assertSame('pending', $commandB->fresh()->status);
    }

    public function test_ack_is_idempotent(): void
    {
        $command = $this->a->statusLog()->create([
            'command' => 'pompa_on',
            'parameters' => [],
            'initiated_by' => 'user',
            'status' => 'pending',
            'expires_at' => now()->addMinutes(5),
        ]);

        $this->withHeader('X-Device-Key', $this->keyA)
            ->postJson("/api/device/commands/{$command->id}/ack", ['status' => 'acknowledged'])
            ->assertOk()
            ->assertJsonPath('already_processed', false);

        $this->withHeader('X-Device-Key', $this->keyA)
            ->postJson("/api/device/commands/{$command->id}/ack", ['status' => 'failed'])
            ->assertOk()
            ->assertJsonPath('already_processed', true)
            ->assertJsonPath('status', 'acknowledged');

        $this->assertSame(1, DeviceStatusLog::where('command', 'pompa_on')->count());
        $this->assertSame('acknowledged', $command->fresh()->status);
        $this->assertNotNull($command->fresh()->acknowledged_at);
    }

    public function test_expired_command_is_not_delivered_and_cannot_be_acknowledged(): void
    {
        $command = $this->a->statusLog()->create([
            'command' => 'pompa_on',
            'parameters' => [],
            'initiated_by' => 'user',
            'status' => 'pending',
            'expires_at' => now()->subMinute(),
        ]);

        $this->withHeader('X-Device-Key', $this->keyA)
            ->getJson('/api/device/commands')
            ->assertOk()
            ->assertJsonCount(0);

        $this->assertSame('expired', $command->fresh()->status);

        $this->withHeader('X-Device-Key', $this->keyA)
            ->postJson("/api/device/commands/{$command->id}/ack", ['status' => 'acknowledged'])
            ->assertOk()
            ->assertJsonPath('already_processed', true);
    }

    public function test_ack_requires_a_valid_device_status(): void
    {
        $command = $this->a->statusLog()->create([
            'command' => 'pompa_on',
            'parameters' => [],
            'initiated_by' => 'user',
            'status' => 'pending',
            'expires_at' => now()->addMinutes(5),
        ]);

        $this->withHeader('X-Device-Key', $this->keyA)
            ->postJson("/api/device/commands/{$command->id}/ack", ['status' => 'online'])
            ->assertStatus(422);

        $this->assertSame('pending', $command->fresh()->status);
    }

    public function test_user_endpoints_still_work_and_never_expose_the_hash(): void
    {
        $this->actingAs($this->owner, 'sanctum')->getJson('/api/devices')->assertOk();

        $response = $this->actingAs($this->owner, 'sanctum')->getJson('/api/devices/'.$this->a->id);
        $response->assertOk();
        $this->assertArrayNotHasKey('api_key_hash', $response->json());
        $this->assertArrayNotHasKey('api_key_issued_at', $response->json());
    }

    public function test_user_token_does_not_open_device_endpoints(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/device/config')
            ->assertUnauthorized();
    }

    public function test_device_key_does_not_open_user_endpoints(): void
    {
        $this->withHeader('X-Device-Key', $this->keyA)
            ->getJson('/api/devices')
            ->assertUnauthorized();
    }

    public function test_device_api_key_is_not_readable_from_user_api(): void
    {
        // Pemilik tetap tidak bisa melihat key lewat API; hanya CLI device:key.
        $this->assertStringNotContainsString(
            $this->keyA,
            $this->actingAs($this->owner, 'sanctum')->getJson('/api/devices')->getContent()
        );
    }
}
