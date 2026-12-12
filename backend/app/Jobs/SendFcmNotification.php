<?php

namespace App\Jobs;

use App\Models\Notification;
use App\Models\NotificationDelivery;
use App\Models\UserFcmToken;
use App\Services\FcmService;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use RuntimeException;

/**
 * Pengiriman push FCM di luar request ESP32.
 *
 * Notifikasi MySQL sudah tersimpan sebelum job ini dibuat; kegagalan
 * pengiriman hanya memengaruhi push, bukan data sensor maupun notifikasi
 * in-app.
 *
 * Hasil per token dibedakan:
 *  - berhasil        -> dicatat di notification_deliveries
 *  - token invalid   -> dinonaktifkan FcmService, tidak diulang
 *  - gagal sementara -> job dilempar agar queue retry (backoff)
 * Token yang sudah punya baris delivery tidak dikirimi ulang saat retry.
 */
class SendFcmNotification implements ShouldQueue
{
    use Queueable;

    public int $tries = 3;

    /** @var list<int> */
    public array $backoff = [10, 30, 60];

    public int $timeout = 60;

    /**
     * @param  array<string, mixed>  $payload  data FCM (tanpa kredensial/token)
     */
    public function __construct(
        public int $notificationId,
        public array $payload = []
    ) {
    }

    public function handle(FcmService $fcm): void
    {
        $notification = Notification::find($this->notificationId);

        // Notifikasi bisa sudah dihapus, sudah terkirim penuh, atau tanpa penerima.
        if ($notification === null || $notification->push_sent_at !== null || ! $notification->user_id) {
            return;
        }

        $tokens = UserFcmToken::active()->forUser($notification->user_id)->get();

        if ($tokens->isEmpty()) {
            return; // tidak ada perangkat aktif: notifikasi in-app tetap ada
        }

        $delivered = NotificationDelivery::where('notification_id', $notification->id)
            ->pluck('user_fcm_token_id')
            ->all();

        $pending = $tokens->reject(fn (UserFcmToken $token) => in_array($token->id, $delivered, true));
        $transientFailures = 0;

        foreach ($pending as $token) {
            if ($fcm->sendToToken($token->token, $notification->title, $notification->message, $this->payload)) {
                NotificationDelivery::create([
                    'notification_id' => $notification->id,
                    'user_fcm_token_id' => $token->id,
                    'sent_at' => now(),
                ]);

                continue;
            }

            // FcmService menonaktifkan token yang benar-benar tidak valid
            // (UNREGISTERED / INVALID_ARGUMENT / SENDER_ID_MISMATCH / NOT_FOUND).
            if (! $token->fresh()->is_active) {
                continue;
            }

            $transientFailures++;
        }

        $hasDelivery = NotificationDelivery::where('notification_id', $notification->id)->exists();

        if ($transientFailures === 0 && $hasDelivery) {
            $notification->forceFill(['push_sent_at' => now()])->save();
        }

        if ($transientFailures > 0) {
            // Sebagian atau semua token gagal sementara: retry hanya untuk
            // token yang belum punya baris delivery.
            throw new RuntimeException("FCM delivery failed for {$transientFailures} token(s)");
        }
    }
}
