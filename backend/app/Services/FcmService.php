<?php

namespace App\Services;

use App\Models\UserFcmToken;
use Google\Auth\ApplicationDefaultCredentials;
use Google\Auth\Credentials\ServiceAccountCredentials;
use Google\Auth\OAuth2;
use GuzzleHttp\Client;
use GuzzleHttp\Exception\GuzzleException;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;

class FcmService
{
    private const SCOPES = ['https://www.googleapis.com/auth/firebase.messaging'];
    private const FCM_API_URL = 'https://fcm.googleapis.com/v1/projects/%s/messages:send';
    private const TOKEN_CACHE_KEY = 'fcm_access_token';
    private const TOKEN_CACHE_TTL = 3300; // 55 minutes (tokens expire in 1 hour)

    private ?string $projectId;
    private ?string $credentialsPath;
    private Client $httpClient;

    public function __construct(?Client $httpClient = null)
    {
        $this->projectId = config('services.firebase.project_id') ?? env('FIREBASE_PROJECT_ID');
        $this->credentialsPath = config('services.firebase.credentials_path') ?? env('FIREBASE_CREDENTIALS_PATH');
        $this->httpClient = $httpClient ?? new Client([
            'timeout' => 10,
            'connect_timeout' => 5,
        ]);
    }

    /**
     * Get OAuth2 access token for FCM API.
     */
    private function getAccessToken(): string
    {
        return Cache::remember(self::TOKEN_CACHE_KEY, self::TOKEN_CACHE_TTL, function () {
            if (! $this->projectId || ! $this->credentialsPath) {
                Log::warning('FCM credentials not configured', [
                    'project_id_set' => !empty($this->projectId),
                    'credentials_path_set' => !empty($this->credentialsPath),
                ]);
                return '';
            }

            try {
                $credentials = new ServiceAccountCredentials(
                    self::SCOPES,
                    $this->credentialsPath
                );

                $credentials->fetchAuthToken();

                return $credentials->getAccessToken() ?? '';
            } catch (\Throwable $e) {
                Log::error('Failed to obtain FCM access token', [
                    'error' => $e->getMessage(),
                    'trace' => $e->getTraceAsString(),
                ]);

                return '';
            }
        });
    }

    /**
     * Send notification to a single device token.
     *
     * @param string $token FCM device token
     * @param string $title Notification title
     * @param string $body Notification body
     * @param array $data Custom data payload (will be stringified)
     * @param array $androidConfig Android-specific config
     * @return bool True if sent successfully
     */
    public function sendToToken(
        string $token,
        string $title,
        string $body,
        array $data = [],
        array $androidConfig = []
    ): bool {
        $accessToken = $this->getAccessToken();

        if (empty($accessToken)) {
            Log::error('FCM: Cannot send notification - no access token');
            return false;
        }

        $message = [
            'message' => [
                'token' => $token,
                'notification' => [
                    'title' => $title,
                    'body' => $body,
                ],
                'data' => array_merge($this->sanitizeData($data), [
                    'click_action' => 'FLUTTER_NOTIFICATION_CLICK',
                ]),
                'android' => array_merge([
                    'priority' => 'high',
                    'notification' => [
                        'channel_id' => 'hydroponic_alerts',
                        'icon' => 'ic_notification',
                        'color' => '#2E7D32',
                        'sound' => 'default',
                    ],
                ], $androidConfig),
            ],
        ];

        try {
            $response = $this->httpClient->post(
                sprintf(self::FCM_API_URL, $this->projectId),
                [
                    'headers' => [
                        'Authorization' => 'Bearer ' . $accessToken,
                        'Content-Type' => 'application/json',
                    ],
                    'json' => $message,
                ]
            );

            $statusCode = $response->getStatusCode();
            $responseBody = $response->getBody()->getContents();

            if ($statusCode === 200) {
                $result = json_decode($responseBody, true);
                Log::info('FCM notification sent successfully', [
                    'message_id' => $result['name'] ?? 'unknown',
                    'token_prefix' => substr($token, 0, 10) . '...',
                ]);
                return true;
            }

            // Handle token errors - mark token as inactive if unregistered
            $this->handleFcmError($token, $statusCode, $responseBody);

            Log::warning('FCM notification failed', [
                'status_code' => $statusCode,
                'response' => $responseBody,
                'token_prefix' => substr($token, 0, 10) . '...',
            ]);

            return false;
        } catch (GuzzleException $e) {
            Log::error('FCM HTTP error', [
                'error' => $e->getMessage(),
                'token_prefix' => substr($token, 0, 10) . '...',
            ]);

            return false;
        } catch (\Throwable $e) {
            Log::error('FCM unexpected error', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
            ]);

            return false;
        }
    }

    /**
     * Send notification to multiple tokens (batch - sequential for simplicity).
     *
     * @param array $tokens Array of FCM tokens
     * @param string $title Notification title
     * @param string $body Notification body
     * @param array $data Custom data payload
     * @return array ['success' => int, 'failed' => int]
     */
    public function sendToMultiple(
        array $tokens,
        string $title,
        string $body,
        array $data = []
    ): array {
        $success = 0;
        $failed = 0;

        foreach ($tokens as $token) {
            if ($this->sendToToken($token, $title, $body, $data)) {
                $success++;
            } else {
                $failed++;
            }
        }

        return ['success' => $success, 'failed' => $failed];
    }

    /**
     * Send notification to all active tokens of a user.
     */
    public function sendToUser(
        int $userId,
        string $title,
        string $body,
        array $data = []
    ): array {
        $tokens = UserFcmToken::active()
            ->forUser($userId)
            ->pluck('token')
            ->toArray();

        if (empty($tokens)) {
            Log::info('FCM: No active tokens for user', ['user_id' => $userId]);
            return ['success' => 0, 'failed' => 0];
        }

        return $this->sendToMultiple($tokens, $title, $body, $data);
    }

    /**
     * Handle FCM-specific errors and update token status.
     */
    private function handleFcmError(string $token, int $statusCode, string $responseBody): void
    {
        // Tokens that should be revoked
        $revokeErrors = [
            'UNREGISTERED' => true,
            'INVALID_ARGUMENT' => true, // often means invalid token format
            'SENDER_ID_MISMATCH' => true,
            'NOT_FOUND' => true,
        ];

        $data = json_decode($responseBody, true);
        $errorCode = $data['error']['status'] ?? '';

        if (isset($revokeErrors[$errorCode])) {
            $revoked = UserFcmToken::where('token', $token)->update(['is_active' => false]);

            if ($revoked) {
                Log::info('FCM: Revoked invalid token', [
                    'error_code' => $errorCode,
                    'token_prefix' => substr($token, 0, 10) . '...',
                ]);
            }
        }
    }

    /**
     * Sanitize data payload - ensure all values are strings.
     */
    private function sanitizeData(array $data): array
    {
        $sanitized = [];

        foreach ($data as $key => $value) {
            if (is_scalar($value) || is_null($value)) {
                $sanitized[$key] = (string) $value;
            } elseif (is_array($value) || is_object($value)) {
                $sanitized[$key] = json_encode($value);
            }
        }

        return $sanitized;
    }

    /**
     * Check if FCM is configured.
     */
    public function isConfigured(): bool
    {
        return !empty($this->projectId) && !empty($this->credentialsPath);
    }
}
