<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\SensorReading;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SensorReadingAccessTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;

    private User $other;

    private Device $device;

    private SensorReading $reading;

    protected function setUp(): void
    {
        parent::setUp();

        $this->owner = User::factory()->create();
        $this->other = User::factory()->create();
        $this->device = Device::create([
            'user_id' => $this->owner->id,
            'name' => 'ESP32-1',
            'status' => 'online',
        ]);
        $this->reading = SensorReading::create([
            'device_id' => $this->device->id,
            'ph_value' => 6.4,
            'temperature' => 26.5,
            'recorded_at' => now()->subMinutes(5),
        ]);
    }

    public function test_read_endpoints_require_authentication(): void
    {
        $this->getJson('/api/sensor-readings')->assertUnauthorized();
        $this->getJson('/api/sensor-readings/'.$this->reading->id)->assertUnauthorized();
        $this->putJson('/api/sensor-readings/'.$this->reading->id, ['ph_value' => 1])->assertUnauthorized();
        $this->deleteJson('/api/sensor-readings/'.$this->reading->id)->assertUnauthorized();

        $this->assertEqualsWithDelta(6.4, (float) $this->reading->fresh()->ph_value, 0.001);
    }

    public function test_esp32_post_endpoint_requires_device_key(): void
    {
        $this->postJson('/api/sensor-readings', [
            'device_id' => $this->device->id,
            'ph_value' => 6.2,
        ])->assertUnauthorized();

        $this->assertSame(1, SensorReading::count());
    }

    public function test_esp32_post_endpoint_still_accepts_data_with_device_key(): void
    {
        $this->withHeader('X-Device-Key', $this->device->issueApiKey())
            ->postJson('/api/sensor-readings', [
                'device_id' => $this->device->id,
                'recorded_at' => now()->subMinutes(2)->toIso8601String(),
                'ph_value' => 6.2,
            ])->assertCreated();

        $this->assertSame(2, SensorReading::count());
    }

    public function test_incoming_reading_marks_device_online_and_stamps_timestamps_in_utc(): void
    {
        $device = Device::create([
            'user_id' => $this->owner->id,
            'name' => 'ESP32-2',
            'status' => 'offline',
        ]);

        $rows = $this->withHeader('X-Device-Key', $device->issueApiKey())
            ->postJson('/api/sensor-readings', [
                'device_id' => $device->id,
                'ph_value' => 6.1,
            ])->assertCreated()->json();

        // recorded_at tidak boleh melenceng dari created_at (dulu selisih zona DB 7-8 jam).
        $reading = SensorReading::findOrFail($rows['id']);
        $this->assertEqualsWithDelta(
            $reading->created_at->timestamp,
            $reading->recorded_at->timestamp,
            120
        );
        $device->refresh();
        $this->assertSame('online', $device->status);
        $this->assertNotNull($device->last_seen);
    }

    public function test_owner_reads_own_device_history(): void
    {
        $rows = $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/sensor-readings')
            ->assertOk()
            ->json();

        $this->assertCount(1, $rows);
        $this->assertSame($this->device->id, $rows[0]['device_id']);
    }

    public function test_owner_can_read_single_reading(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/sensor-readings/'.$this->reading->id)
            ->assertOk()
            ->assertJsonPath('id', $this->reading->id);
    }

    public function test_other_user_list_is_empty(): void
    {
        $this->actingAs($this->other, 'sanctum')
            ->getJson('/api/sensor-readings')
            ->assertOk()
            ->assertExactJson([]);
    }

    public function test_other_user_cannot_read_foreign_reading(): void
    {
        $this->actingAs($this->other, 'sanctum')
            ->getJson('/api/sensor-readings/'.$this->reading->id)
            ->assertNotFound();
    }

    public function test_device_id_manipulation_does_not_leak_foreign_data(): void
    {
        $this->actingAs($this->other, 'sanctum')
            ->getJson('/api/sensor-readings?device_id='.$this->device->id)
            ->assertOk()
            ->assertExactJson([]);
    }

    public function test_other_user_cannot_update_or_delete_foreign_reading(): void
    {
        $this->actingAs($this->other, 'sanctum')
            ->putJson('/api/sensor-readings/'.$this->reading->id, ['ph_value' => 1])
            ->assertNotFound();

        $this->actingAs($this->other, 'sanctum')
            ->deleteJson('/api/sensor-readings/'.$this->reading->id)
            ->assertNotFound();

        $this->assertEqualsWithDelta(6.4, (float) $this->reading->fresh()->ph_value, 0.001);
    }

    public function test_owner_can_update_and_delete_own_reading(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->putJson('/api/sensor-readings/'.$this->reading->id, ['ph_value' => 6.9])
            ->assertOk()
            ->assertJsonPath('ph_value', '6.90');

        $this->actingAs($this->owner, 'sanctum')
            ->deleteJson('/api/sensor-readings/'.$this->reading->id)
            ->assertOk();

        $this->assertNull($this->reading->fresh());
    }
}
