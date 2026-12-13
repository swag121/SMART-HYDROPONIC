<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Ambang batas sensor per perangkat (layar "pengaturan sensor.png").
 * Hanya pemilik perangkat yang boleh membaca/menulis.
 */
class SensorSettingTest extends TestCase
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
            'name' => 'ESP32-Kebun',
            'type' => 'hydroponic',
            'status' => 'online',
        ]);
    }

    public function test_requires_authentication(): void
    {
        $this->getJson('/api/devices/'.$this->device->id.'/sensor-settings')->assertUnauthorized();
        $this->putJson('/api/devices/'.$this->device->id.'/sensor-settings', [])->assertUnauthorized();
    }

    public function test_owner_starts_with_no_thresholds(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/devices/'.$this->device->id.'/sensor-settings')
            ->assertOk()
            ->assertExactJson([]);
    }

    public function test_owner_saves_and_reads_thresholds(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->putJson('/api/devices/'.$this->device->id.'/sensor-settings', [
                'thresholds' => [
                    ['sensor' => 'ph', 'min' => 6, 'max' => 7],
                    ['sensor' => 'tds', 'min' => 800, 'max' => 1200],
                    ['sensor' => 'temp', 'min' => 22, 'max' => 28],
                ],
            ])
            ->assertOk()
            ->assertJsonCount(3);

        $body = $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/devices/'.$this->device->id.'/sensor-settings')
            ->assertOk()
            ->json();

        $this->assertCount(3, $body);
        $ph = collect($body)->firstWhere('sensor', 'ph');
        // JSON menulis 6.0 sebagai 6, jadi bandingkan sebagai angka.
        $this->assertEquals(6, $ph['min_value']);
        $this->assertEquals(7, $ph['max_value']);
    }

    public function test_saving_twice_updates_instead_of_duplicating(): void
    {
        $url = '/api/devices/'.$this->device->id.'/sensor-settings';
        $payload = ['thresholds' => [['sensor' => 'ph', 'min' => 5, 'max' => 8]]];

        $this->actingAs($this->owner, 'sanctum')->putJson($url, $payload)->assertOk();
        $this->actingAs($this->owner, 'sanctum')
            ->putJson($url, ['thresholds' => [['sensor' => 'ph', 'min' => 5.5, 'max' => 6.5]]])
            ->assertOk();

        $rows = $this->actingAs($this->owner, 'sanctum')->getJson($url)->json();
        $this->assertCount(1, $rows);
        $this->assertSame(5.5, $rows[0]['min_value']);
    }

    public function test_null_thresholds_clear_a_sensor(): void
    {
        $url = '/api/devices/'.$this->device->id.'/sensor-settings';

        $this->actingAs($this->owner, 'sanctum')
            ->putJson($url, ['thresholds' => [['sensor' => 'ph', 'min' => 6, 'max' => 7]]])
            ->assertOk();

        $rows = $this->actingAs($this->owner, 'sanctum')
            ->putJson($url, ['thresholds' => [['sensor' => 'ph', 'min' => null, 'max' => null]]])
            ->assertOk()
            ->json();

        $this->assertNull($rows[0]['min_value']);
        $this->assertNull($rows[0]['max_value']);
    }

    public function test_min_must_be_lower_than_max(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->putJson('/api/devices/'.$this->device->id.'/sensor-settings', [
                'thresholds' => [['sensor' => 'ph', 'min' => 7, 'max' => 6]],
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['thresholds.0.min']);
    }

    public function test_unknown_sensor_is_rejected(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->putJson('/api/devices/'.$this->device->id.'/sensor-settings', [
                'thresholds' => [['sensor' => 'kelembapan', 'min' => 1, 'max' => 2]],
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['thresholds.0.sensor']);
    }

    public function test_other_user_cannot_read_or_write(): void
    {
        $other = User::factory()->create();
        $url = '/api/devices/'.$this->device->id.'/sensor-settings';

        $this->actingAs($other, 'sanctum')->getJson($url)->assertNotFound();
        $this->actingAs($other, 'sanctum')
            ->putJson($url, ['thresholds' => [['sensor' => 'ph', 'min' => 6, 'max' => 7]]])
            ->assertNotFound();
    }

    public function test_thresholds_are_per_device(): void
    {
        $second = Device::create([
            'user_id' => $this->owner->id,
            'name' => 'ESP32-Kedua',
            'type' => 'hydroponic',
            'status' => 'offline',
        ]);

        $this->actingAs($this->owner, 'sanctum')->putJson(
            '/api/devices/'.$this->device->id.'/sensor-settings',
            ['thresholds' => [['sensor' => 'ph', 'min' => 6, 'max' => 7]]]
        )->assertOk();

        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/devices/'.$second->id.'/sensor-settings')
            ->assertOk()
            ->assertExactJson([]);
    }
}
