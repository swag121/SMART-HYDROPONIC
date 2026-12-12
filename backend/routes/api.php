<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\SensorReadingController;
use App\Http\Controllers\DeviceController;
use App\Http\Controllers\SensorTypeController;
use App\Http\Controllers\DeviceStatusLogController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\SettingController;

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

// Autentikasi belum diimplementasikan (Sanctum belum terpasang pada proyek ini).
// Endpoint tetap membalas 401 yang jelas agar klien tidak menerima 500.
Route::get('/user', fn () => response()->json(['message' => 'Unauthenticated.'], 401));

// Sensor Reading Endpoints (ESP32 POST)
Route::post('/sensor-readings', [SensorReadingController::class, 'store']);
Route::get('/sensor-readings', [SensorReadingController::class, 'index']);
Route::get('/sensor-readings/{id}', [SensorReadingController::class, 'show']);
Route::put('/sensor-readings/{id}', [SensorReadingController::class, 'update']);
Route::delete('/sensor-readings/{id}', [SensorReadingController::class, 'destroy']);

// Device Endpoints
Route::get('/devices', [DeviceController::class, 'index']);
Route::post('/devices', [DeviceController::class, 'store']);
Route::get('/devices/{id}', [DeviceController::class, 'show']);
Route::put('/devices/{id}', [DeviceController::class, 'update']);
Route::delete('/devices/{id}', [DeviceController::class, 'destroy']);

// Sensor Type Endpoints
Route::get('/sensor-types', [SensorTypeController::class, 'index']);

// Device Status Log Endpoints
Route::get('/device-status-logs', [DeviceStatusLogController::class, 'index']);

// Notification Endpoints
Route::get('/notifications', [NotificationController::class, 'index']);

// Setting Endpoints
Route::get('/settings', [SettingController::class, 'index']);
Route::get('/settings/{key}', [SettingController::class, 'byKey']);