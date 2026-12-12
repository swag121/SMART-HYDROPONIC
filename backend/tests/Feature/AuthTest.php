<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_register_and_receives_token(): void
    {
        $response = $this->postJson('/api/auth/register', [
            'name' => 'Petani Uji',
            'email' => 'petani.uji@contoh.id',
            'password' => 'rahasia123',
        ]);

        $response->assertCreated()
            ->assertJsonStructure(['user' => ['id', 'name', 'email'], 'token'])
            ->assertJsonMissingPath('user.password');

        $this->assertNotEmpty($response->json('token'));
        $this->assertTrue(Hash::check('rahasia123', User::first()->password));
    }

    public function test_duplicate_email_is_rejected(): void
    {
        User::factory()->create(['email' => 'sudah.ada@contoh.id']);

        $this->postJson('/api/auth/register', [
            'name' => 'Petani Kedua',
            'email' => 'sudah.ada@contoh.id',
            'password' => 'rahasia123',
        ])->assertStatus(422)->assertJsonValidationErrors('email');
    }

    public function test_short_password_is_rejected(): void
    {
        $this->postJson('/api/auth/register', [
            'name' => 'Petani Uji',
            'email' => 'pendek@contoh.id',
            'password' => 'pendek',
        ])->assertStatus(422)->assertJsonValidationErrors('password');
    }

    public function test_login_returns_token_for_valid_credentials(): void
    {
        User::factory()->create([
            'email' => 'petani@contoh.id',
            'password' => 'rahasia123',
        ]);

        $this->postJson('/api/auth/login', [
            'email' => 'petani@contoh.id',
            'password' => 'rahasia123',
        ])->assertOk()->assertJsonStructure(['user', 'token']);
    }

    public function test_login_rejects_wrong_password(): void
    {
        User::factory()->create([
            'email' => 'petani@contoh.id',
            'password' => 'rahasia123',
        ]);

        $this->postJson('/api/auth/login', [
            'email' => 'petani@contoh.id',
            'password' => 'salah-total',
        ])->assertStatus(422)->assertJsonValidationErrors('email');
    }

    public function test_profile_requires_valid_token(): void
    {
        $this->getJson('/api/auth/me')->assertUnauthorized();

        $user = User::factory()->create(['email' => 'petani@contoh.id', 'password' => 'rahasia123']);
        $token = $user->createToken('mobile')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/auth/me')
            ->assertOk()
            ->assertJsonPath('email', 'petani@contoh.id')
            ->assertJsonMissingPath('password');
    }

    public function test_logout_revokes_the_token(): void
    {
        $user = User::factory()->create(['email' => 'petani@contoh.id', 'password' => 'rahasia123']);
        $token = $user->createToken('mobile')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/auth/logout')
            ->assertOk();

        // Guard Sanctum menyimpan user pada instance aplikasi yang dipakai ulang
        // oleh test, jadi guard perlu direset sebelum permintaan berikutnya.
        $this->app['auth']->forgetGuards();

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/auth/me')
            ->assertUnauthorized();

        $this->assertSame(0, $user->tokens()->count());
    }
}
