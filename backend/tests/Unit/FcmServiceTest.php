<?php

namespace Tests\Unit;

use App\Models\UserFcmToken;
use App\Services\FcmService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use ReflectionMethod;
use Tests\TestCase;

class FcmServiceTest extends TestCase
{
    use RefreshDatabase;

    public function test_send_returns_false_without_credentials_and_does_not_throw(): void
    {
        config([
            'services.firebase.project_id' => null,
            'services.firebase.credentials_path' => null,
        ]);

        $service = new FcmService();

        $this->assertFalse($service->isConfigured());
        $this->assertFalse($service->sendToToken('device-token', 'Judul', 'Pesan'));
    }

    public function test_unregistered_token_is_revoked(): void
    {
        $token = UserFcmToken::factory()->create(['is_active' => true]);

        $this->callHandleError($token->token, 404, ['error' => ['status' => 'UNREGISTERED']]);

        $this->assertFalse($token->fresh()->is_active);
    }

    public function test_transient_fcm_error_keeps_token_active(): void
    {
        $token = UserFcmToken::factory()->create(['is_active' => true]);

        $this->callHandleError($token->token, 503, ['error' => ['status' => 'UNAVAILABLE']]);

        $this->assertTrue($token->fresh()->is_active);
    }

    private function callHandleError(string $token, int $statusCode, array $body): void
    {
        $method = new ReflectionMethod(FcmService::class, 'handleFcmError');
        $method->setAccessible(true);

        $method->invoke(new FcmService(), $token, $statusCode, json_encode($body));
    }
}
