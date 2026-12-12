<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\Notification;
use App\Models\Setting;
use App\Models\User;
use App\Models\UserFcmToken;
use App\Services\FcmService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Mockery;
use Tests\TestCase;

class SensorNotificationTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;

    private Device $device;

    protected function setUp(): void
    {
        parent::setUp();

        $this->owner = User::factory()->create();
        $this->device = Device::create([
            'user_id' => $this->owner->id,
            'name' => 'ESP32-1',
            'status' => 'online',
        ]);

        Setting::create(['key' => 'sensor.ph.min', 'value' => '5.5']);
        Setting::create(['key' => 'sensor.ph.max', 'value' => '6.5']);
        Setting::create(['key' => 'sensor.tds.min', 'value' => '500']);
        Setting::create(['key' => 'sensor.tds.max', 'value' => '1200']);
        Setting::create(['key' => 'sensor.temp.min', 'value' => '20']);
        Setting::create(['key' => 'sensor.temp.max', 'value' => '30']);
    }

    private function reading(array $values): \Illuminate\Testing\TestResponse
    {
        return $this->postJson('/api/sensor-readings', array_merge(
            ['device_id' => $this->device->id],
            $values
        ));
    }

    private function fakePush(bool $succeeds = true, int $expectedCalls = 1): Mockery\MockInterface
    {
        $mock = $this->mock(FcmService::class);

        $expectation = $mock->shouldReceive('sendToUser');
        if ($expectedCalls > 0) {
            $expectation->times($expectedCalls);
        } else {
            $expectation->never();
        }

        $expectation->andReturn($succeeds ? ['success' => 1, 'failed' => 0] : ['success' => 0, 'failed' => 1]);

        return $mock;
    }

    public function test_normal_reading_does_not_create_notification(): void
    {
        $this->fakePush(expectedCalls: 0);

        $this->reading(['ph_value' => 6.0, 'tds_value' => 800, 'temperature' => 25])->assertCreated();

        $this->assertSame(0, Notification::count());
    }

    public function test_reading_above_threshold_creates_notification(): void
    {
        $this->fakePush();

        $this->reading(['ph_value' => 7.2])->assertCreated();

        $notification = Notification::sole();
        $this->assertSame($this->owner->id, $notification->user_id);
        $this->assertSame($this->device->id, $notification->device_id);
        $this->assertSame('ph.high', $notification->alert_key);
        $this->assertSame('warning', $notification->type);
        $this->assertStringContainsString('7.20', $notification->message);
        $this->assertStringContainsString('ESP32-1', $notification->message);
    }

    public function test_reading_below_threshold_creates_notification(): void
    {
        $this->fakePush();

        $this->reading(['tds_value' => 300])->assertCreated();

        $notification = Notification::sole();
        $this->assertSame('tds.low', $notification->alert_key);
        $this->assertStringContainsString('rendah', $notification->title);
    }

    public function test_sensor_without_threshold_does_not_create_notification(): void
    {
        Setting::query()->delete();
        $this->fakePush(expectedCalls: 0);

        $this->reading(['ph_value' => 7.2, 'tds_value' => 300, 'temperature' => 40])->assertCreated();

        $this->assertSame(0, Notification::count());
    }

    public function test_only_configured_threshold_side_is_evaluated(): void
    {
        Setting::where('key', 'sensor.ph.min')->delete();
        $this->fakePush(expectedCalls: 1);

        $this->reading(['ph_value' => 4.0])->assertCreated();
        $this->assertSame(0, Notification::count(), 'no minimum configured, no low alert');

        $this->reading(['ph_value' => 7.2])->assertCreated();
        $this->assertSame(1, Notification::count());
        $this->assertSame('ph.high', Notification::sole()->alert_key);
    }

    public function test_invalid_reading_is_rejected_and_never_notifies(): void
    {
        $this->fakePush(expectedCalls: 0);

        $this->reading(['ph_value' => 42])->assertStatus(422)->assertJsonValidationErrors('ph_value');
        $this->reading(['temperature' => 99])->assertStatus(422)->assertJsonValidationErrors('temperature');
        $this->reading(['humidity' => 150])->assertStatus(422)->assertJsonValidationErrors('humidity');

        $this->assertSame(0, Notification::count());
    }

    public function test_repeated_breach_does_not_duplicate_notification(): void
    {
        $this->fakePush();

        $this->reading(['ph_value' => 7.2])->assertCreated();
        $this->reading(['ph_value' => 7.4])->assertCreated();
        $this->reading(['ph_value' => 7.6])->assertCreated();

        $this->assertSame(1, Notification::count());
    }

    public function test_normal_condition_then_new_breach_notifies_again(): void
    {
        $this->fakePush(expectedCalls: 2);

        $this->reading(['ph_value' => 7.2])->assertCreated();
        $this->reading(['ph_value' => 6.0])->assertCreated();

        $this->travel(11)->minutes();

        $this->reading(['ph_value' => 7.1])->assertCreated();

        $this->assertSame(2, Notification::count());
    }

    public function test_flapping_inside_cooldown_is_suppressed(): void
    {
        $this->fakePush();

        $this->reading(['ph_value' => 7.2])->assertCreated();
        $this->reading(['ph_value' => 6.0])->assertCreated();
        $this->reading(['ph_value' => 7.2])->assertCreated();

        $this->assertSame(1, Notification::count());
    }

    public function test_stale_reading_is_stored_but_does_not_notify(): void
    {
        $this->fakePush(expectedCalls: 0);

        $this->reading([
            'ph_value' => 7.2,
            'recorded_at' => now()->subHour()->toDateTimeString(),
        ])->assertCreated();

        $this->assertSame(1, \App\Models\SensorReading::count());
        $this->assertSame(0, Notification::count());
    }

    public function test_device_owner_only_receives_notification_for_own_device(): void
    {
        $other = User::factory()->create();
        UserFcmToken::factory()->create(['user_id' => $other->id]);

        $this->mock(FcmService::class)
            ->shouldReceive('sendToUser')
            ->once()
            ->with($this->owner->id, Mockery::any(), Mockery::any(), Mockery::any())
            ->andReturn(['success' => 0, 'failed' => 0]);

        $this->reading(['ph_value' => 7.2])->assertCreated();

        $notification = Notification::sole();
        $this->assertSame($this->owner->id, $notification->user_id);
        $this->assertSame(0, Notification::where('user_id', $other->id)->count());
    }

    public function test_device_without_owner_does_not_notify(): void
    {
        $this->device->update(['user_id' => null]);
        $this->fakePush(expectedCalls: 0);

        $this->reading(['ph_value' => 7.2])->assertCreated();

        $this->assertSame(0, Notification::count());
    }

    public function test_notification_is_kept_when_user_has_no_active_token(): void
    {
        // Real FcmService, no Firebase credentials in the test env and no token: send is skipped.
        $this->reading(['ph_value' => 7.2])->assertCreated();

        $this->assertSame(1, Notification::count());
    }

    public function test_notification_is_kept_when_fcm_fails(): void
    {
        $this->mock(FcmService::class)
            ->shouldReceive('sendToUser')
            ->andThrow(new \RuntimeException('fcm unavailable'));

        $this->reading(['ph_value' => 7.2])->assertCreated();

        $this->assertSame(1, Notification::count());
        $this->assertSame(1, \App\Models\SensorReading::count());
    }
}
