<?php

namespace Tests\Feature;

use App\Models\Notification;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class NotificationTest extends TestCase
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

    private function notificationFor(User $user, array $attributes = []): Notification
    {
        return Notification::create(array_merge([
            'user_id' => $user->id,
            'title' => 'pH tinggi',
            'message' => 'pH air di atas ambang.',
            'type' => 'warning',
        ], $attributes));
    }

    public function test_all_notification_endpoints_require_authentication(): void
    {
        $notification = $this->notificationFor($this->owner);

        $this->getJson('/api/notifications')->assertUnauthorized();
        $this->getJson('/api/notifications/'.$notification->id)->assertUnauthorized();
        $this->postJson('/api/notifications/'.$notification->id.'/read')->assertUnauthorized();
        $this->deleteJson('/api/notifications/'.$notification->id)->assertUnauthorized();

        $this->assertFalse($notification->fresh()->read);
    }

    public function test_list_returns_only_own_notifications_newest_first(): void
    {
        $this->notificationFor($this->owner, ['title' => 'Lama', 'type' => 'info']);
        $this->notificationFor($this->owner, ['title' => 'Baru']);
        $this->notificationFor($this->other, ['title' => 'Punya orang lain']);

        $rows = $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/notifications')
            ->assertOk()
            ->json();

        $this->assertCount(2, $rows);
        $this->assertSame('Baru', $rows[0]['title']);
        $this->assertNotContains('Punya orang lain', array_column($rows, 'title'));
    }

    public function test_list_is_empty_for_user_without_notifications(): void
    {
        $this->notificationFor($this->other);

        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/notifications')
            ->assertOk()
            ->assertExactJson([]);
    }

    public function test_owner_can_open_detail(): void
    {
        $notification = $this->notificationFor($this->owner, [
            'title' => 'Pompa mati',
            'message' => 'Pompa berhenti mengalir.',
            'type' => 'error',
        ]);

        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/notifications/'.$notification->id)
            ->assertOk()
            ->assertJsonPath('title', 'Pompa mati')
            ->assertJsonPath('read', false);
    }

    public function test_detail_returns_404_for_unknown_id(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/notifications/999')
            ->assertNotFound();
    }

    public function test_user_cannot_open_another_users_notification(): void
    {
        $notification = $this->notificationFor($this->other);

        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/notifications/'.$notification->id)
            ->assertNotFound();
    }

    public function test_mark_read_updates_own_notification(): void
    {
        $notification = $this->notificationFor($this->owner);

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/notifications/'.$notification->id.'/read')
            ->assertOk()
            ->assertJsonPath('read', true);

        $this->assertTrue($notification->fresh()->read);
    }

    public function test_user_cannot_mark_read_another_users_notification(): void
    {
        $notification = $this->notificationFor($this->other);

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/notifications/'.$notification->id.'/read')
            ->assertNotFound();

        $this->assertFalse($notification->fresh()->read);
    }

    public function test_owner_can_delete_own_notification(): void
    {
        $notification = $this->notificationFor($this->owner);

        $this->actingAs($this->owner, 'sanctum')
            ->deleteJson('/api/notifications/'.$notification->id)
            ->assertOk();

        $this->assertNull($notification->fresh());
    }

    public function test_user_cannot_delete_another_users_notification(): void
    {
        $notification = $this->notificationFor($this->other);

        $this->actingAs($this->owner, 'sanctum')
            ->deleteJson('/api/notifications/'.$notification->id)
            ->assertNotFound();

        $this->assertNotNull($notification->fresh());
    }
}
