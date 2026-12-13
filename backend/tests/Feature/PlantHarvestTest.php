<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\Harvest;
use App\Models\Plant;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class PlantHarvestTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;

    private User $other;

    protected function setUp(): void
    {
        parent::setUp();
        $this->owner = User::factory()->create();
        $this->other = User::factory()->create();
    }

    private function payload(array $override = []): array
    {
        return array_merge([
            'name' => 'Selada Rak A',
            'variety' => 'Keriting',
            'planted_at' => today()->subDays(10)->toDateString(),
            'slot_count' => 24,
            'rack_position' => 'Rak A - Tingkat 1',
            'harvest_days' => 35,
        ], $override);
    }

    public function test_plants_require_authentication(): void
    {
        $this->getJson('/api/plants')->assertUnauthorized();
        $this->postJson('/api/plants', $this->payload())->assertUnauthorized();
        $this->getJson('/api/harvests')->assertUnauthorized();
    }

    public function test_owner_can_create_and_list_only_own_plants(): void
    {
        $created = $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/plants', $this->payload())
            ->assertCreated()
            ->assertJsonPath('data.name', 'Selada Rak A')
            ->assertJsonPath('data.stage', 'semai')
            ->assertJsonPath('data.age_days', 10)
            ->assertJsonPath('data.days_to_harvest', 25)
            ->assertJsonPath('data.progress_percent', 29)
            ->json('data');

        Plant::create($this->payload(['name' => 'Milik lain', 'user_id' => $this->other->id]));

        $ids = collect($this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/plants')->assertOk()->json('data'))->pluck('id')->all();
        $this->assertSame([$created['id']], $ids);

        $this->actingAs($this->other, 'sanctum')
            ->getJson('/api/plants/'.$created['id'])->assertNotFound();
        $this->actingAs($this->other, 'sanctum')
            ->putJson('/api/plants/'.$created['id'], ['name' => 'Diubah'])->assertNotFound();
        $this->actingAs($this->other, 'sanctum')
            ->deleteJson('/api/plants/'.$created['id'])->assertNotFound();
    }

    public function test_plant_validation_rejects_future_date_and_foreign_device(): void
    {
        $foreign = Device::create([
            'user_id' => $this->other->id,
            'name' => 'ESP32 lain',
            'type' => 'hydroponic',
            'status' => 'offline',
        ]);

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/plants', $this->payload([
                'planted_at' => now()->timezone('Asia/Jakarta')->addDay()->toDateString(),
            ]))
            ->assertUnprocessable()
            ->assertJsonValidationErrors('planted_at');

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/plants', $this->payload(['device_id' => $foreign->id]))
            ->assertUnprocessable()
            ->assertJsonValidationErrors('device_id');

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/plants', $this->payload(['slot_count' => 0, 'harvest_days' => 366]))
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['slot_count', 'harvest_days']);
    }

    public function test_harvest_creates_record_and_marks_plant_harvested(): void
    {
        $plant = Plant::create($this->payload(['user_id' => $this->owner->id]));

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/plants/'.$plant->id.'/harvest', [
                'weight_kg' => 1.25,
                'note' => 'Daun lebat',
            ])
            ->assertOk()
            ->assertJsonPath('data.stage', 'panen');

        $this->assertNotNull($plant->fresh()->harvested_at);
        $this->assertDatabaseHas('harvests', [
            'user_id' => $this->owner->id,
            'plant_id' => $plant->id,
            'weight_kg' => 1.25,
        ]);

        // Tanaman yang sudah dipanen tidak masuk daftar aktif.
        $aktif = $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/plants?status=aktif')->json('data');
        $this->assertSame([], $aktif);

        // Panen ganda ditolak.
        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/plants/'.$plant->id.'/harvest')
            ->assertUnprocessable();
    }

    public function test_harvest_without_weight_is_allowed_and_not_faked(): void
    {
        $plant = Plant::create($this->payload(['user_id' => $this->owner->id]));

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/plants/'.$plant->id.'/harvest')
            ->assertOk();

        $harvest = Harvest::where('plant_id', $plant->id)->firstOrFail();
        $this->assertNull($harvest->weight_kg);
    }

    public function test_other_user_cannot_harvest_or_read_harvests(): void
    {
        $plant = Plant::create($this->payload(['user_id' => $this->owner->id]));

        $this->actingAs($this->other, 'sanctum')
            ->postJson('/api/plants/'.$plant->id.'/harvest')->assertNotFound();

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/plants/'.$plant->id.'/harvest', [
                'weight_kg' => 2,
                'harvested_at' => now()->subDay()->toIso8601String(),
            ])->assertOk();

        $rows = $this->actingAs($this->other, 'sanctum')
            ->getJson('/api/harvests')->assertOk()->json('data');
        $this->assertSame([], $rows);
    }

    public function test_harvest_report_filters_date_range_and_returns_duration(): void
    {
        $plant = Plant::create($this->payload([
            'user_id' => $this->owner->id,
            'planted_at' => today()->subDays(40)->toDateString(),
            'harvest_days' => 35,
        ]));
        Harvest::create([
            'user_id' => $this->owner->id,
            'plant_id' => $plant->id,
            'weight_kg' => 3.5,
            'harvested_at' => now()->subDay(),
        ]);
        Harvest::create([
            'user_id' => $this->owner->id,
            'plant_id' => $plant->id,
            'weight_kg' => 9.0,
            'harvested_at' => now()->subDays(60),
        ]);

        $rows = $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/harvests?from='.today()->subDays(7)->toDateString()
                .'&to='.today()->toDateString())
            ->assertOk()
            ->json('data');

        $this->assertCount(1, $rows);
        $this->assertSame(3.5, $rows[0]['weight_kg']);
        $this->assertSame(39, $rows[0]['duration_days']);
        $this->assertSame('Selada Rak A', $rows[0]['plant_name']);

        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/harvests?from=2026-12-10&to=2026-12-01')
            ->assertUnprocessable();
    }
}
