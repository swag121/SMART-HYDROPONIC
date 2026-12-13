<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AiAnalysisTest extends TestCase
{
    use RefreshDatabase;

    public function test_requires_authentication(): void
    {
        $this->getJson('/api/ai-analysis')->assertUnauthorized();
    }

    public function test_reports_unavailable_without_fake_findings(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user, 'sanctum')
            ->getJson('/api/ai-analysis')
            ->assertOk()
            ->assertJsonPath('available', false)
            ->assertJsonPath('summary', null)
            ->assertJsonPath('findings', [])
            ->assertJsonPath('recommendations', [])
            ->assertJsonPath('prediction', null)
            ->assertJsonPath('provider', null);
    }

    public function test_foreign_device_is_not_found(): void
    {
        $owner = User::factory()->create();
        $other = User::factory()->create();
        $device = Device::create([
            'user_id' => $owner->id,
            'name' => 'ESP32-A',
            'status' => 'online',
        ]);

        $this->actingAs($other, 'sanctum')
            ->getJson('/api/ai-analysis?device_id='.$device->id)
            ->assertNotFound();
    }
}
