<?php

namespace Tests\Feature;

use App\Models\CareLog;
use App\Models\Plant;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CareLogTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;

    private User $other;

    private Plant $plant;

    protected function setUp(): void
    {
        parent::setUp();
        $this->owner = User::factory()->create();
        $this->other = User::factory()->create();
        $this->plant = Plant::create([
            'user_id' => $this->owner->id,
            'name' => 'Selada',
            'planted_at' => today()->subDays(5)->toDateString(),
            'slot_count' => 12,
            'rack_position' => 'Rak A',
            'harvest_days' => 35,
        ]);
    }

    public function test_care_logs_require_authentication(): void
    {
        $this->getJson('/api/plants/'.$this->plant->id.'/care-logs')->assertUnauthorized();
        $this->postJson('/api/plants/'.$this->plant->id.'/care-logs', ['kind' => 'nutrisi'])
            ->assertUnauthorized();
    }

    public function test_owner_can_create_and_list_logs(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/plants/'.$this->plant->id.'/care-logs', [
                'kind' => 'nutrisi',
                'note' => 'NPK 5 ml',
            ])
            ->assertCreated()
            ->assertJsonPath('kind', 'nutrisi')
            ->assertJsonPath('note', 'NPK 5 ml');

        $rows = $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/plants/'.$this->plant->id.'/care-logs')
            ->assertOk()
            ->json();

        $this->assertCount(1, $rows);
        $this->assertSame('nutrisi', $rows[0]['kind']);
    }

    public function test_empty_history_is_empty_list_not_fake_entries(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/plants/'.$this->plant->id.'/care-logs')
            ->assertOk()
            ->assertExactJson([]);
    }

    public function test_other_user_cannot_read_or_add_logs(): void
    {
        $this->actingAs($this->other, 'sanctum')
            ->getJson('/api/plants/'.$this->plant->id.'/care-logs')->assertNotFound();

        $this->actingAs($this->other, 'sanctum')
            ->postJson('/api/plants/'.$this->plant->id.'/care-logs', ['kind' => 'pengecekan'])
            ->assertNotFound();

        $this->assertSame(0, CareLog::count());
    }

    public function test_invalid_kind_is_rejected(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/plants/'.$this->plant->id.'/care-logs', ['kind' => 'palsu'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('kind');
    }
}
