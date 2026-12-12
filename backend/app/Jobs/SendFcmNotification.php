<?php

namespace App\Jobs;

use App\Models\Notification;
use App\Services\FcmService;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use RuntimeException;

/**
 * Pengiriman push FCM di luar request ESP32.
 *
 * Notifikasi MySQL sudah tersimpan sebelum job ini dibuat; kegagalan
 * pengiriman hanya memengaruhi push, bukan data sensor maupun notifikasi
 * in-app. `push_sent_at` membuat job yang diulang tidak mengirim push yang
 * sama dua kali.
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

        // Notifikasi bisa sudah dihapus, sudah terkirim, atau tidak punya penerima.
        if ($notification === null || $notification->push_sent_at !== null || ! $notification->user_id) {
            return;
        }

        $result = $fcm->sendToUser(
            $notification->user_id,
            $notification->title,
            $notification->message,
            $this->payload
        );

        if (($result['success'] ?? 0) > 0) {
            $notification->forceFill(['push_sent_at' => now()])->save();

            return;
        }

        if (($result['failed'] ?? 0) > 0) {
            // Semua token gagal: biarkan queue mencoba ulang sesuai backoff.
            throw new RuntimeException('FCM delivery failed for every token');
        }

        // Tidak ada token aktif: notifikasi in-app tetap ada, tidak ada yang
        // perlu diulang.
    }
}
