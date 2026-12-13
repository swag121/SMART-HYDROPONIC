<?php

namespace Tests\Feature;

use App\Models\NotificationPreference;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class NotificationPreferenceTest extends TestCase
{
    use RefreshDatabase;

    /** Autentikasi memakai guard sanctum tanpa token manual. */
    private function masuk(User $user): self
    {
        return $this->actingAs($user, 'sanctum');
    }

    public function test_tanpa_token_ditolak(): void
    {
        $this->getJson('/api/notification-preferences')->assertStatus(401);
        $this->putJson('/api/notification-preferences', [])->assertStatus(401);
    }

    public function test_pengguna_baru_mendapat_nilai_bawaan(): void
    {
        $user = User::factory()->create();

        $this->masuk($user)
            ->getJson('/api/notification-preferences')
            ->assertOk()
            ->assertJson([
                'sensor_alert' => true,
                'device_offline' => true,
                'schedule_reminder' => true,
                'tips' => false,
                'quiet_hours' => false,
            ]);

        // Dibuat sekali saja, bukan baris baru tiap GET.
        $this->assertSame(1, NotificationPreference::count());
    }

    public function test_simpan_dan_baca_kembali(): void
    {
        $user = User::factory()->create();
        $this->masuk($user)->putJson('/api/notification-preferences', [
            'sensor_alert' => true,
            'device_offline' => false,
            'schedule_reminder' => false,
            'tips' => true,
            'quiet_hours' => true,
            'quiet_start' => '21:30',
            'quiet_end' => '05:15',
        ])->assertOk()->assertJson([
            'device_offline' => false,
            'tips' => true,
            'quiet_hours' => true,
        ]);

        $body = $this->masuk($user)
            ->getJson('/api/notification-preferences')->assertOk()->json();

        $this->assertSame('21:30', substr($body['quiet_start'], 0, 5));
        $this->assertSame('05:15', substr($body['quiet_end'], 0, 5));
    }

    public function test_jam_tenang_tidak_boleh_sama(): void
    {
        $user = User::factory()->create();

        $this->masuk($user)->putJson('/api/notification-preferences', [
            'quiet_hours' => true,
            'quiet_start' => '22:00',
            'quiet_end' => '22:00',
        ])->assertStatus(422)->assertJsonValidationErrors('quiet_end');
    }

    public function test_format_jam_dan_tipe_data_divalidasi(): void
    {
        $user = User::factory()->create();

        $this->masuk($user)->putJson('/api/notification-preferences', [
            'quiet_start' => 'jam sepuluh',
            'sensor_alert' => 'mungkin',
        ])->assertStatus(422)->assertJsonValidationErrors(['quiet_start', 'sensor_alert']);
    }

    public function test_preferensi_terpisah_per_pengguna(): void
    {
        $a = User::factory()->create();
        $b = User::factory()->create();

        $this->masuk($a)
            ->putJson('/api/notification-preferences', ['tips' => true])
            ->assertOk();

        $this->masuk($b)
            ->getJson('/api/notification-preferences')
            ->assertOk()
            ->assertJson(['tips' => false]);

        $this->assertSame(2, NotificationPreference::count());
    }
}
