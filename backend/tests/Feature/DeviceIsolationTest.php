<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\Plant;
use App\Models\SensorReading;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Dua perangkat milik pengguna yang sama tidak boleh saling tertukar. */
class DeviceIsolationTest extends TestCase
{
    use RefreshDatabase;

    public function test_readings_are_filtered_by_own_device(): void
    {
        $owner = User::factory()->create();
        $a = Device::create(['user_id' => $owner->id, 'name' => 'ESP32-A', 'status' => 'online']);
        $b = Device::create(['user_id' => $owner->id, 'name' => 'ESP32-B', 'status' => 'online']);

        SensorReading::create(['device_id' => $a->id, 'ph_value' => 6.4]);
        SensorReading::create(['device_id' => $b->id, 'ph_value' => 5.6]);

        $rowsA = $this->actingAs($owner, 'sanctum')
            ->getJson('/api/sensor-readings?device_id='.$a->id)->assertOk()->json();
        $rowsB = $this->actingAs($owner, 'sanctum')
            ->getJson('/api/sensor-readings?device_id='.$b->id)->assertOk()->json();

        $this->assertCount(1, $rowsA);
        $this->assertCount(1, $rowsB);
        $this->assertSame($a->id, $rowsA[0]['device_id']);
        $this->assertSame($b->id, $rowsB[0]['device_id']);
        $this->assertEqualsWithDelta(6.4, (float) $rowsA[0]['ph_value'], 0.001);
        $this->assertEqualsWithDelta(5.6, (float) $rowsB[0]['ph_value'], 0.001);
    }

    public function test_plant_list_filter_returns_only_that_device(): void
    {
        $owner = User::factory()->create();
        $a = Device::create(['user_id' => $owner->id, 'name' => 'ESP32-A', 'status' => 'online']);
        $b = Device::create(['user_id' => $owner->id, 'name' => 'ESP32-B', 'status' => 'online']);

        Plant::create([
            'user_id' => $owner->id, 'device_id' => $a->id, 'name' => 'Selada A',
            'planted_at' => today()->toDateString(), 'slot_count' => 4,
            'rack_position' => 'Rak A', 'harvest_days' => 30,
        ]);
        Plant::create([
            'user_id' => $owner->id, 'device_id' => $b->id, 'name' => 'Selada B',
            'planted_at' => today()->toDateString(), 'slot_count' => 4,
            'rack_position' => 'Rak B', 'harvest_days' => 30,
        ]);

        $rows = $this->actingAs($owner, 'sanctum')
            ->getJson('/api/plants?device_id='.$a->id)->assertOk()->json('data');

        $this->assertCount(1, $rows);
        $this->assertSame($a->id, $rows[0]['device_id']);
        $this->assertSame('Selada A', $rows[0]['name']);
    }

    public function test_other_user_cannot_read_two_device_data(): void
    {
        $owner = User::factory()->create();
        $other = User::factory()->create();
        $device = Device::create(['user_id' => $owner->id, 'name' => 'ESP32-A', 'status' => 'online']);
        SensorReading::create(['device_id' => $device->id, 'ph_value' => 6.4]);

        $this->actingAs($other, 'sanctum')
            ->getJson('/api/sensor-readings?device_id='.$device->id)
            ->assertOk()
            ->assertExactJson([]);
    }
}
