<?php

namespace Tests\Feature;

use App\Jobs\SendFcmNotification;
use App\Models\Device;
use App\Models\Notification;
use App\Models\NotificationDelivery;
use App\Models\User;
use App\Models\UserFcmToken;
use App\Services\FcmService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Mockery;
use RuntimeException;
use Tests\TestCase;

class SendFcmNotificationJobTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;

    protected function setUp(): void
    {
        parent::setUp();

        $this->owner = User::factory()->create();
    }

    private function notification(): Notification
    {
        $device = Device::create([
            'user_id' => $this->owner->id,
            'name' => 'ESP32-1',
            'status' => 'online',
        ]);

        return Notification::create([
            'user_id' => $this->owner->id,
            'device_id' => $device->id,
            'alert_key' => 'ph.high',
            'title' => 'pH air terlalu tinggi',
            'message' => 'pH air terukur 7.20, di atas batas maksimum 6.50. Perangkat: ESP32-1.',
            'type' => 'warning',
        ]);
    }

    private function token(string $value, bool $active = true): UserFcmToken
    {
        return UserFcmToken::create([
            'user_id' => $this->owner->id,
            'token' => $value,
            'platform' => 'android',
            'is_active' => $active,
        ]);
    }

    private function handleJob(Notification $notification): void
    {
        (new SendFcmNotification($notification->id, ['notification_id' => $notification->id]))
            ->handle(app(FcmService::class));
    }

    public function test_all_tokens_succeed_and_are_recorded(): void
    {
        $notification = $this->notification();
        $first = $this->token('token-a');
        $second = $this->token('token-b');

        $this->mock(FcmService::class)
            ->shouldReceive('sendToToken')
            ->twice()
            ->andReturn(true);

        $this->handleJob($notification);

        $this->assertSame(2, NotificationDelivery::count());
        $this->assertNotNull($notification->fresh()->push_sent_at);
        $this->assertDatabaseHas('notification_deliveries', ['user_fcm_token_id' => $first->id]);
        $this->assertDatabaseHas('notification_deliveries', ['user_fcm_token_id' => $second->id]);
    }

    public function test_all_tokens_fail_transiently_and_job_throws_for_retry(): void
    {
        $notification = $this->notification();
        $this->token('token-a');
        $this->token('token-b');

        $this->mock(FcmService::class)
            ->shouldReceive('sendToToken')
            ->twice()
            ->andReturn(false); // token tetap aktif -> gagal sementara

        try {
            $this->handleJob($notification);
            $this->fail('Exception retry FCM tidak dilempar');
        } catch (RuntimeException $e) {
            $this->assertStringContainsString('FCM delivery failed for 2 token(s)', $e->getMessage());
        }

        $this->assertSame(0, NotificationDelivery::count());
        $this->assertNull($notification->fresh()->push_sent_at);
    }

    public function test_partial_success_retries_only_the_failed_token(): void
    {
        $notification = $this->notification();
        $ok = $this->token('token-ok');
        $bad = $this->token('token-bad');

        $fcm = $this->mock(FcmService::class);
        $fcm->shouldReceive('sendToToken')
            ->with($ok->token, Mockery::any(), Mockery::any(), Mockery::any())
            ->once()
            ->andReturn(true);
        $fcm->shouldReceive('sendToToken')
            ->with($bad->token, Mockery::any(), Mockery::any(), Mockery::any())
            ->once()
            ->andReturn(false);

        try {
            $this->handleJob($notification);
            $this->fail('Exception retry FCM tidak dilempar');
        } catch (RuntimeException $e) {
            $this->assertStringContainsString('1 token(s)', $e->getMessage());
        }

        $this->assertDatabaseHas('notification_deliveries', ['user_fcm_token_id' => $ok->id]);
        $this->assertDatabaseMissing('notification_deliveries', ['user_fcm_token_id' => $bad->id]);
        $this->assertNull($notification->fresh()->push_sent_at);

        // Retry: token yang sudah berhasil tidak dikirimi ulang.
        $retry = $this->mock(FcmService::class);
        $retry->shouldReceive('sendToToken')
            ->with($bad->token, Mockery::any(), Mockery::any(), Mockery::any())
            ->once()
            ->andReturn(true);

        $this->handleJob($notification);

        $this->assertSame(2, NotificationDelivery::count());
        $this->assertNotNull($notification->fresh()->push_sent_at);
    }

    public function test_invalid_token_is_not_retried(): void
    {
        $notification = $this->notification();
        $invalid = $this->token('token-invalid');

        // FcmService menonaktifkan token yang tidak valid lalu mengembalikan false.
        $this->mock(FcmService::class)
            ->shouldReceive('sendToToken')
            ->once()
            ->andReturnUsing(function () use ($invalid) {
                $invalid->revoke();

                return false;
            });

        $this->handleJob($notification); // tidak boleh melempar exception

        $this->assertFalse($invalid->fresh()->is_active);
        $this->assertSame(0, NotificationDelivery::count());
        $this->assertNull($notification->fresh()->push_sent_at);
    }

    public function test_retried_job_does_not_resend_after_full_success(): void
    {
        $notification = $this->notification();
        $this->token('token-a');

        $this->mock(FcmService::class)
            ->shouldReceive('sendToToken')
            ->once()
            ->andReturn(true);

        $this->handleJob($notification);
        $this->handleJob($notification); // push_sent_at sudah terisi -> berhenti

        $this->assertSame(1, NotificationDelivery::count());
    }

    public function test_no_active_token_is_not_treated_as_failure(): void
    {
        $notification = $this->notification();
        $this->token('token-off', active: false);

        $this->mock(FcmService::class)->shouldNotReceive('sendToToken');

        $this->handleJob($notification);

        $this->assertNull($notification->fresh()->push_sent_at);
        $this->assertNotNull($notification->fresh(), 'notifikasi in-app tetap ada');
    }

    public function test_deleted_notification_is_ignored(): void
    {
        $notification = $this->notification();
        $notification->delete();

        $this->mock(FcmService::class)->shouldNotReceive('sendToToken');

        $this->handleJob($notification);

        $this->assertSame(0, Notification::count());
    }
}
