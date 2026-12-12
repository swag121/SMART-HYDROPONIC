<?php

namespace Tests\Feature;

use App\Jobs\SendFcmNotification;
use App\Models\Device;
use App\Models\Notification;
use App\Models\User;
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

    public function test_sends_push_and_marks_notification_sent(): void
    {
        $notification = $this->notification();
        $payload = ['notification_id' => $notification->id, 'alert_key' => 'ph.high'];

        $this->mock(FcmService::class)
            ->shouldReceive('sendToUser')
            ->once()
            ->with(
                $this->owner->id,
                'pH air terlalu tinggi',
                Mockery::type('string'),
                Mockery::on(fn (array $data) => $data['notification_id'] === $notification->id
                    && ! array_key_exists('token', $data))
            )
            ->andReturn(['success' => 1, 'failed' => 0]);

        (new SendFcmNotification($notification->id, $payload))->handle(app(FcmService::class));

        $this->assertNotNull($notification->fresh()->push_sent_at);
    }

    public function test_retried_job_does_not_resend_an_already_delivered_push(): void
    {
        $notification = $this->notification();
        $notification->forceFill(['push_sent_at' => now()->subMinute()])->save();

        $this->mock(FcmService::class)->shouldNotReceive('sendToUser');

        (new SendFcmNotification($notification->id, []))->handle(app(FcmService::class));

        $this->assertNotNull($notification->fresh()->push_sent_at);
    }

    public function test_throws_when_every_token_fails_so_queue_can_retry(): void
    {
        $notification = $this->notification();

        $this->mock(FcmService::class)
            ->shouldReceive('sendToUser')
            ->once()
            ->andReturn(['success' => 0, 'failed' => 2]);

        try {
            (new SendFcmNotification($notification->id, []))->handle(app(FcmService::class));
            $this->fail('Exception retry FCM tidak dilempar');
        } catch (RuntimeException $e) {
            $this->assertStringContainsString('FCM delivery failed', $e->getMessage());
        }

        $this->assertNull($notification->fresh()->push_sent_at, 'belum terkirim, tidak boleh ditandai');
    }

    public function test_no_active_token_is_not_treated_as_failure(): void
    {
        $notification = $this->notification();

        $this->mock(FcmService::class)
            ->shouldReceive('sendToUser')
            ->once()
            ->andReturn(['success' => 0, 'failed' => 0]);

        (new SendFcmNotification($notification->id, []))->handle(app(FcmService::class));

        $this->assertNull($notification->fresh()->push_sent_at);
        $this->assertNotNull($notification->fresh(), 'notifikasi in-app tetap ada');
    }

    public function test_deleted_notification_is_ignored(): void
    {
        $notification = $this->notification();
        $notification->delete();

        $this->mock(FcmService::class)->shouldNotReceive('sendToUser');

        (new SendFcmNotification($notification->id, []))->handle(app(FcmService::class));

        $this->assertSame(0, Notification::count());
    }
}
