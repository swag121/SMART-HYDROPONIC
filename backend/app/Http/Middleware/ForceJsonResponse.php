<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Klien API (Flutter, ESP32, curl) tidak selalu mengirim Accept JSON. Tanpa
 * header itu, Laravel mencoba redirect ke rute `login` web yang tidak ada di
 * aplikasi ini dan berakhir 500. Semua permintaan /api dianggap minta JSON.
 */
class ForceJsonResponse
{
    public function handle(Request $request, Closure $next): Response
    {
        $request->headers->set('Accept', 'application/json');

        return $next($request);
    }
}
