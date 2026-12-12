<?php

namespace Tests\Feature;

use App\Models\Notification;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class NotificationTest extends TestCase
{
    use RefreshDatabase;

    public function test_list_is_empty_without_data(): void
    {
        $this->getJson('/api/notifications')->assertOk()->assertExactJson([]);
    }

    public function test_list_returns_newest_first(): void
    {
        Notification::create(['title' => 'Lama', 'message' => 'a', 'type' => 'info']);
        Notification::create(['title' => 'Baru', 'message' => 'b', 'type' => 'warning']);

        $rows = $this->getJson('/api/notifications')->assertOk()->json();

        $this->assertCount(2, $rows);
        $this->assertSame('Baru', $rows[0]['title']);
    }

    public function test_detail_returns_single_notification(): void
    {
        $notification = Notification::create([
            'title' => 'Pompa mati',
            'message' => 'Pompa berhenti mengalir.',
            'type' => 'error',
        ]);

        $this->getJson('/api/notifications/'.$notification->id)
            ->assertOk()
            ->assertJsonPath('title', 'Pompa mati')
            ->assertJsonPath('read', false);
    }

    public function test_detail_returns_404_for_unknown_id(): void
    {
        $this->getJson('/api/notifications/999')->assertNotFound();
    }

    public function test_mark_read_updates_status(): void
    {
        $notification = Notification::create([
            'title' => 'Nutrisi rendah',
            'message' => 'TDS di bawah ambang.',
            'type' => 'warning',
        ]);

        $this->postJson('/api/notifications/'.$notification->id.'/read')
            ->assertOk()
            ->assertJsonPath('read', true);

        $this->assertTrue($notification->fresh()->read);
    }
}
