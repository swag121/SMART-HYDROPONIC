<?php

namespace App\Providers;

use App\Models\Device;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Batas per perangkat (bukan per IP): beberapa ESP32 bisa berada di satu
        // jaringan/NAPT, jadi IP bukan pembeda yang adil. Key dibaca langsung
        // agar batas tetap benar walau middleware throttle jalan lebih dulu.
        $byDevice = function (Request $request) {
            $device = $request->attributes->get('authenticated_device')
                ?? Device::findByApiKey(trim((string) $request->header('X-Device-Key', '')));

            return $device?->id ?? 'ip:'.$request->ip();
        };

        // 30/menit: kirim normal tiap 30-60 detik (1-2/menit), sisanya untuk retry.
        RateLimiter::for('device-ingest', fn (Request $r) => Limit::perMinute(30)->by($byDevice($r)));

        // 12/menit: heartbeat disarankan 60 detik (1/menit); toleran 5x gagal-kirim.
        RateLimiter::for('device-heartbeat', fn (Request $r) => Limit::perMinute(12)->by($byDevice($r)));

        // 60/menit: polling perintah 5-10 detik (6-12/menit); ruang untuk polling cepat sesekali.
        RateLimiter::for('device-poll', fn (Request $r) => Limit::perMinute(60)->by($byDevice($r)));

        // 30/menit: ack hanya setelah eksekusi; retry ack tetap di bawah batas.
        RateLimiter::for('device-ack', fn (Request $r) => Limit::perMinute(30)->by($byDevice($r)));
    }
}
