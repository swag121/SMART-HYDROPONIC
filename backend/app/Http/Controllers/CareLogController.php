<?php

namespace App\Http\Controllers;

use App\Models\CareLog;
use App\Models\Plant;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

/** Riwayat perawatan milik satu tanaman; tanaman orang lain -> 404. */
class CareLogController extends Controller
{
    public function index(Request $request, string $plantId)
    {
        $plant = $this->ownedPlant($request, $plantId);

        return response()->json(
            CareLog::where('plant_id', $plant->id)
                ->orderByDesc('logged_at')
                ->orderByDesc('id')
                ->get()
        );
    }

    public function store(Request $request, string $plantId)
    {
        $plant = $this->ownedPlant($request, $plantId);

        $validator = Validator::make($request->all(), [
            'kind' => 'required|in:nutrisi,penggantian_air,pengecekan,panen',
            'note' => 'nullable|string|max:1000',
            'logged_at' => 'nullable|date|before_or_equal:now',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Catatan perawatan tidak valid.',
                'errors' => $validator->errors(),
            ], 422);
        }

        $data = $validator->validated();
        $log = CareLog::create([
            'plant_id' => $plant->id,
            'user_id' => $request->user()->id,
            'kind' => $data['kind'],
            'note' => $data['note'] ?? null,
            'logged_at' => $data['logged_at'] ?? now(),
        ]);

        return response()->json($log, 201);
    }

    private function ownedPlant(Request $request, string $id): Plant
    {
        return Plant::where('user_id', $request->user()->id)->findOrFail($id);
    }
}
