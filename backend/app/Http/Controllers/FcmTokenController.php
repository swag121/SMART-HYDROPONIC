<?php

namespace App\Http\Controllers;

use App\Models\UserFcmToken;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;

class FcmTokenController extends Controller
{
    /**
     * Register or update FCM token for the authenticated user.
     */
    public function store(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'token' => 'required|string|max:255',
            'device_name' => 'nullable|string|max:100',
            'platform' => ['nullable', Rule::in(['android', 'ios', 'web'])],
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Validation failed',
                'errors' => $validator->errors(),
            ], 422);
        }

        $user = $request->user();

        // Remove any existing token with the same value (prevent duplicates)
        UserFcmToken::where('token', $request->token)->delete();

        // Optionally limit number of active tokens per user
        $activeCount = $user->fcmTokens()->where('is_active', true)->count();
        if ($activeCount >= 5) {
            // Revoke oldest inactive or least recently used
            $oldest = $user->fcmTokens()
                ->where('is_active', true)
                ->oldest('last_used_at')
                ->first();

            if ($oldest) {
                $oldest->revoke();
            }
        }

        $fcmToken = $user->fcmTokens()->create([
            'token' => $request->token,
            'device_name' => $request->device_name,
            'platform' => $request->platform ?? 'android',
            'is_active' => true,
        ]);

        return response()->json([
            'message' => 'FCM token registered successfully',
            'data' => [
                'id' => $fcmToken->id,
                'device_name' => $fcmToken->device_name,
                'platform' => $fcmToken->platform,
                'is_active' => $fcmToken->is_active,
                'created_at' => $fcmToken->created_at?->toIso8601String(),
            ],
        ], 201);
    }

    /**
     * Get all FCM tokens for the authenticated user.
     */
    public function index(Request $request): JsonResponse
    {
        $tokens = $request->user()->fcmTokens()
            ->select(['id', 'device_name', 'platform', 'is_active', 'last_used_at', 'created_at'])
            ->latest()
            ->get();

        return response()->json([
            'data' => $tokens->map(function ($token) {
                return [
                    'id' => $token->id,
                    'device_name' => $token->device_name,
                    'platform' => $token->platform,
                    'is_active' => $token->is_active,
                    'last_used_at' => $token->last_used_at?->toIso8601String(),
                    'created_at' => $token->created_at?->toIso8601String(),
                ];
            }),
        ]);
    }

    /**
     * Revoke (deactivate) an FCM token.
     */
    public function destroy(Request $request, string $tokenId): JsonResponse
    {
        $fcmToken = $request->user()->fcmTokens()->findOrFail($tokenId);

        $fcmToken->revoke();

        return response()->json([
            'message' => 'FCM token revoked successfully',
        ]);
    }

    /**
     * Revoke FCM token by token value (for logout from client).
     */
    public function revokeByToken(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'token' => 'required|string|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Validation failed',
                'errors' => $validator->errors(),
            ], 422);
        }

        $revoked = $request->user()->fcmTokens()
            ->where('token', $request->token)
            ->update(['is_active' => false]);

        if ($revoked) {
            return response()->json([
                'message' => 'FCM token revoked successfully',
            ]);
        }

        return response()->json([
            'message' => 'Token not found',
        ], 404);
    }
}
