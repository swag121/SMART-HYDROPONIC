<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\SensorReadingController;
use App\Http\Controllers\DeviceController;
use App\Http\Controllers\SensorTypeController;
use App\Http\Controllers\DeviceStatusLogController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\SettingController;
use App\Http\Controllers\ScheduleController;
use App\Http\Controllers\SensorSettingController;
use App\Http\Controllers\NotificationPreferenceController;
use App\Http\Controllers\PlantController;
use App\Http\Controllers\HarvestController;
use App\Http\Controllers\CareLogController;
use App\Http\Controllers\AiAnalysisController;
use App\Http\Controllers\DeviceApiController;

use App\Http\Controllers\ProfileController;
/*
|-------------------------------------------------------------------------- 
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the ApiRouteServiceProvider within a group which
| is assigned the "api" middleware group. Enjoy building your API!
|
*/

// Autentikasi (Sanctum, token bearer)
Route::post('/auth/register', [AuthController::class, 'register'])->middleware('throttle:6,1');
Route::post('/auth/login', [AuthController::class, 'login'])->middleware('throttle:6,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/profile', [ProfileController::class, 'show']);
    Route::put('/profile', [ProfileController::class, 'update']);
    Route::put('/profile/password', [ProfileController::class, 'updatePassword']);
    Route::get('/auth/me', [AuthController::class, 'me']);
    Route::post('/auth/logout', [AuthController::class, 'logout']);
    Route::get('/user', fn (Request $request) => $request->user());

    // FCM Token Management
    Route::post('/device-token', [\App\Http\Controllers\FcmTokenController::class, 'store'])->middleware('throttle:10,1');
    Route::get('/device-tokens', [\App\Http\Controllers\FcmTokenController::class, 'index']);
    Route::delete('/device-token/{id}', [\App\Http\Controllers\FcmTokenController::class, 'destroy']);
    Route::post('/device-token/revoke', [\App\Http\Controllers\FcmTokenController::class, 'revokeByToken']);
});

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/devices', [DeviceController::class, 'index']);
    Route::get('/devices/{id}', [DeviceController::class, 'show']);
    Route::get('/device-status-logs', [DeviceStatusLogController::class, 'index']);
    // Tanpa auth:sanctum controller selalu 401 karena memakai $request->user().
    Route::post('/devices', [DeviceController::class, 'store']);
    Route::put('/devices/{id}', [DeviceController::class, 'update']);
    Route::delete('/devices/{id}', [DeviceController::class, 'destroy']);
    // Ambang batas sensor per perangkat (layar "pengaturan sensor")
    Route::get('/devices/{id}/sensor-settings', [SensorSettingController::class, 'index']);
    Route::put('/devices/{id}/sensor-settings', [SensorSettingController::class, 'update']);
});

// Device Control Endpoint (NEW - requires auth)
Route::post('/devices/{id}/control', [DeviceController::class, 'control'])->middleware('auth:sanctum');

// Schedule Endpoints (NEW - requires auth)
Route::get('/schedules', [ScheduleController::class, 'index'])->middleware('auth:sanctum');
Route::post('/schedules', [ScheduleController::class, 'store'])->middleware('auth:sanctum');
Route::get('/schedules/{id}', [ScheduleController::class, 'show'])->middleware('auth:sanctum');
Route::put('/schedules/{id}', [ScheduleController::class, 'update'])->middleware('auth:sanctum');
Route::delete('/schedules/{id}', [ScheduleController::class, 'destroy'])->middleware('auth:sanctum');

// Sensor Reading Endpoints (ESP32 POST) — wajib X-Device-Key, bukan sesi pengguna
Route::post('/sensor-readings', [SensorReadingController::class, 'store'])
    ->middleware(['device.auth', 'throttle:device-ingest']);

// API perangkat ESP32: hanya perangkat terautentikasi, hanya datanya sendiri
Route::middleware('device.auth')->prefix('device')->group(function () {
    Route::get('/me', [DeviceApiController::class, 'me'])->middleware('throttle:device-poll');
    Route::post('/heartbeat', [DeviceApiController::class, 'heartbeat'])->middleware('throttle:device-heartbeat');
    Route::get('/config', [DeviceApiController::class, 'config'])->middleware('throttle:device-poll');
    Route::get('/schedules', [DeviceApiController::class, 'schedules'])->middleware('throttle:device-poll');
    Route::get('/commands', [DeviceApiController::class, 'commands'])->middleware('throttle:device-poll');
    Route::post('/commands/{id}/ack', [DeviceApiController::class, 'acknowledge'])->middleware('throttle:device-ack');
});

// Riwayat dan detail sensor hanya untuk pemilik perangkat (dashboard aplikasi)
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/sensor-readings', [SensorReadingController::class, 'index']);
    Route::get('/sensor-readings/{id}', [SensorReadingController::class, 'show']);
    Route::put('/sensor-readings/{id}', [SensorReadingController::class, 'update']);
    Route::delete('/sensor-readings/{id}', [SensorReadingController::class, 'destroy']);
});

// Notification Endpoints (personal - hanya pemilik notifikasi)
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::get('/notifications/{id}', [NotificationController::class, 'show']);
    Route::post('/notifications/{id}/read', [NotificationController::class, 'markRead']);
    Route::delete('/notifications/{id}', [NotificationController::class, 'destroy']);
});

// Sensor Type Endpoints (public lookup)
Route::get('/sensor-types', [SensorTypeController::class, 'index']);

// Setting Endpoints (public?)
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/notification-preferences', [NotificationPreferenceController::class, 'show']);
    Route::put('/notification-preferences', [NotificationPreferenceController::class, 'update']);
});

Route::get('/settings', [SettingController::class, 'index']);
Route::get('/settings/{key}', [SettingController::class, 'byKey']);

// Tanaman & panen milik pengguna (auth:sanctum)
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/plants', [PlantController::class, 'index']);
    Route::post('/plants', [PlantController::class, 'store']);
    Route::get('/plants/{id}', [PlantController::class, 'show']);
    Route::put('/plants/{id}', [PlantController::class, 'update']);
    Route::delete('/plants/{id}', [PlantController::class, 'destroy']);
    Route::post('/plants/{id}/harvest', [PlantController::class, 'harvest']);
    Route::get('/plants/{id}/care-logs', [CareLogController::class, 'index']);
    Route::post('/plants/{id}/care-logs', [CareLogController::class, 'store']);
    Route::get('/harvests', [HarvestController::class, 'index']);
    Route::get('/ai-analysis', [AiAnalysisController::class, 'show']);
});
