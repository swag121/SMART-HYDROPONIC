<?php

namespace Tests\Feature;

use App\Models\User;
use App\Models\UserFcmToken;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class FcmTokenTest extends TestCase
{
    use RefreshDatabase;

    public function test_register_fcm_token_requires_authentication(): void
    {
        $this->postJson('/api/device-token', [
            'token' => 'fake-token-123',
        ])->assertUnauthorized();
    }

    public function test_register_fcm_token_validates_input(): void
    {
        $user = User::factory()->create();

        // Missing token
        $this->actingAs($user, 'sanctum')
            ->postJson('/api/device-token', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors('token');

        // Token too long
        $this->actingAs($user, 'sanctum')
            ->postJson('/api/device-token', [
                'token' => str_repeat('a', 256),
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors('token');

        // Invalid platform
        $this->actingAs($user, 'sanctum')
            ->postJson('/api/device-token', [
                'token' => 'valid-token',
                'platform' => 'invalid',
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors('platform');
    }

    public function test_register_fcm_token_success(): void
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user, 'sanctum')
            ->postJson('/api/device-token', [
                'token' => 'fake-fcm-token-abc123',
                'device_name' => 'Test Device',
                'platform' => 'android',
            ]);

        $response->assertCreated()
            ->assertJsonStructure([
                'message',
                'data' => ['id', 'device_name', 'platform', 'is_active', 'created_at'],
            ])
            ->assertJsonPath('data.device_name', 'Test Device')
            ->assertJsonPath('data.platform', 'android')
            ->assertJsonPath('data.is_active', true);

        $this->assertDatabaseHas('user_fcm_tokens', [
            'user_id' => $user->id,
            'token' => 'fake-fcm-token-abc123',
            'device_name' => 'Test Device',
            'platform' => 'android',
            'is_active' => true,
        ]);
    }

    public function test_register_duplicate_token_updates_existing(): void
    {
        $user = User::factory()->create();

        // Register first time
        $this->actingAs($user, 'sanctum')
            ->postJson('/api/device-token', [
                'token' => 'duplicate-token',
                'device_name' => 'First Device',
            ])->assertCreated();

        // Register same token again with different device name
        $response = $this->actingAs($user, 'sanctum')
            ->postJson('/api/device-token', [
                'token' => 'duplicate-token',
                'device_name' => 'Second Device',
            ]);

        $response->assertCreated()
            ->assertJsonPath('data.device_name', 'Second Device');

        // Should only have one record
        $this->assertDatabaseCount('user_fcm_tokens', 1);
    }

    public function test_user_cannot_register_token_for_another_user(): void
    {
        $user1 = User::factory()->create();
        $user2 = User::factory()->create();

        // User1 registers a token
        $this->actingAs($user1, 'sanctum')
            ->postJson('/api/device-token', [
                'token' => 'shared-token',
            ])->assertCreated();

        // User2 tries to register the same token - will take ownership
        $this->actingAs($user2, 'sanctum')
            ->postJson('/api/device-token', [
                'token' => 'shared-token',
            ])->assertCreated();

        // Token should now belong to user2 (unique constraint on token globally)
        $this->assertDatabaseHas('user_fcm_tokens', [
            'user_id' => $user2->id,
            'token' => 'shared-token',
        ]);

        $this->assertDatabaseMissing('user_fcm_tokens', [
            'user_id' => $user1->id,
            'token' => 'shared-token',
        ]);
    }

    public function test_list_fcm_tokens_requires_authentication(): void
    {
        $this->getJson('/api/device-tokens')->assertUnauthorized();
    }

    public function test_list_fcm_tokens_returns_user_tokens(): void
    {
        $user = User::factory()->create();

        UserFcmToken::factory()->count(3)->create([
            'user_id' => $user->id,
            'is_active' => true,
        ]);

        UserFcmToken::factory()->create([
            'user_id' => $user->id,
            'is_active' => false,
        ]);

        // Another user's token should not appear
        UserFcmToken::factory()->create([
            'user_id' => User::factory()->create()->id,
            'is_active' => true,
        ]);

        $response = $this->actingAs($user, 'sanctum')
            ->getJson('/api/device-tokens');

        $response->assertOk()
            ->assertJsonStructure(['data' => [['id', 'device_name', 'platform', 'is_active', 'last_used_at', 'created_at']]]);

        $data = $response->json('data');
        $this->assertCount(4, $data); // 3 active + 1 inactive

        // Verify token values are not exposed
        foreach ($data as $item) {
            $this->assertArrayNotHasKey('token', $item);
        }
    }

    public function test_revoke_fcm_token_by_id_requires_authentication(): void
    {
        $this->deleteJson('/api/device-token/1')->assertUnauthorized();
    }

    public function test_revoke_fcm_token_by_id_success(): void
    {
        $user = User::factory()->create();

        $fcmToken = UserFcmToken::factory()->create([
            'user_id' => $user->id,
            'is_active' => true,
        ]);

        $response = $this->actingAs($user, 'sanctum')
            ->deleteJson("/api/device-token/{$fcmToken->id}");

        $response->assertOk()
            ->assertJsonPath('message', 'FCM token revoked successfully');

        $this->assertDatabaseHas('user_fcm_tokens', [
            'id' => $fcmToken->id,
            'is_active' => false,
        ]);
    }

    public function test_user_cannot_revoke_another_users_token(): void
    {
        $user1 = User::factory()->create();
        $user2 = User::factory()->create();

        $fcmToken = UserFcmToken::factory()->create([
            'user_id' => $user2->id,
            'is_active' => true,
        ]);

        $this->actingAs($user1, 'sanctum')
            ->deleteJson("/api/device-token/{$fcmToken->id}")
            ->assertNotFound();
    }

    public function test_revoke_fcm_token_by_value_success(): void
    {
        $user = User::factory()->create();

        UserFcmToken::factory()->create([
            'user_id' => $user->id,
            'token' => 'token-to-revoke',
            'is_active' => true,
        ]);

        $response = $this->actingAs($user, 'sanctum')
            ->postJson('/api/device-token/revoke', [
                'token' => 'token-to-revoke',
            ]);

        $response->assertOk()
            ->assertJsonPath('message', 'FCM token revoked successfully');

        $this->assertDatabaseHas('user_fcm_tokens', [
            'user_id' => $user->id,
            'token' => 'token-to-revoke',
            'is_active' => false,
        ]);
    }

    public function test_revoke_fcm_token_by_value_not_found(): void
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user, 'sanctum')
            ->postJson('/api/device-token/revoke', [
                'token' => 'non-existent-token',
            ]);

        $response->assertStatus(404)
            ->assertJsonPath('message', 'Token not found');
    }

    public function test_revoke_fcm_token_by_value_requires_token_field(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/device-token/revoke', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors('token');
    }

    public function test_token_limit_enforced(): void
    {
        $user = User::factory()->create();

        // Create 5 active tokens
        for ($i = 1; $i <= 5; $i++) {
            UserFcmToken::factory()->create([
                'user_id' => $user->id,
                'token' => "token-{$i}",
                'is_active' => true,
            ]);
        }

        // Register a 6th token - should revoke the oldest
        $this->actingAs($user, 'sanctum')
            ->postJson('/api/device-token', [
                'token' => 'token-6',
                'device_name' => 'New Device',
            ])->assertCreated();

        // Should still have max 5 active tokens
        $activeCount = UserFcmToken::where('user_id', $user->id)
            ->where('is_active', true)
            ->count();

        $this->assertLessThanOrEqual(5, $activeCount);
    }
}
