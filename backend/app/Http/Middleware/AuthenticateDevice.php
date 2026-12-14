<?php

namespace App\Http\Middleware;

use App\Models\Device;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Autentikasi perangkat ESP32 lewat header X-Device-Key.
 * Terpisah dari Sanctum: middleware ini tidak menyentuh sesi pengguna.
 */
class AuthenticateDevice
{
    public function handle(Request $request, Closure $next): Response
    {
        $key = trim((string) $request->header('X-Device-Key', ''));
        $device = $key === '' ? null : Device::findByApiKey($key);

        if (! $device) {
            // Pesan sama untuk key kosong, salah, dan dicabut: tidak membocorkan
            // apakah sebuah kredensial pernah ada.
            return response()->json(['message' => 'Kredensial perangkat tidak valid.'], 401);
        }

        $request->attributes->set('authenticated_device', $device);

        return $next($request);
    }
}
