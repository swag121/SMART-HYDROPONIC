<?php

namespace App\Http\Controllers;

use App\Http\Resources\PlantResource;
use App\Models\Harvest;
use App\Models\Plant;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;

/**
 * Tanaman milik pengguna (kontrak: docs/API_CONTRACT_PLANTS.md).
 *
 * Semua query difilter user_id dari token. Tanaman milik pengguna lain
 * menghasilkan 404, bukan 403, supaya keberadaannya tidak bocor.
 */
class PlantController extends Controller
{
    /** Tanggal hari ini menurut zona petani (WIB), bukan UTC server. */
    private function todayJakarta(): string
    {
        return now()->timezone('Asia/Jakarta')->toDateString();
    }

    public function index(Request $request)
    {
        $query = Plant::where('user_id', $request->user()->id);

        if ($request->filled('stage')) {
            $query->where('stage', $request->query('stage'));
        }
        if ($request->filled('device_id')) {
            $query->where('device_id', $request->query('device_id'));
        }
        if ($request->query('status') === 'aktif') {
            $query->whereNull('harvested_at');
        } elseif ($request->query('status') === 'panen') {
            $query->whereNotNull('harvested_at');
        }

        return PlantResource::collection($query->orderBy('planted_at')->get());
    }

    public function store(Request $request)
    {
        $user = $request->user();

        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:80',
            'variety' => 'nullable|string|max:40',
            'planted_at' => 'required|date|before_or_equal:'.$this->todayJakarta(),
            'slot_count' => 'required|integer|min:1|max:512',
            'rack_position' => 'required|string|max:40',
            'device_id' => [
                'nullable',
                'integer',
                Rule::exists('devices', 'id')->where('user_id', $user->id),
            ],
            'harvest_days' => 'nullable|integer|min:1|max:365',
            'notes' => 'nullable|string|max:1000',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Data tanaman tidak valid.',
                'errors' => $validator->errors(),
            ], 422);
        }

        $plant = Plant::create($validator->validated() + [
            'user_id' => $user->id,
            'stage' => 'semai',
        ]);

        return (new PlantResource($plant))->response()->setStatusCode(201);
    }

    public function show(Request $request, string $id)
    {
        $plant = Plant::where('user_id', $request->user()->id)->findOrFail($id);
        return new PlantResource($plant);
    }

    public function update(Request $request, string $id)
    {
        $user = $request->user();
        $plant = Plant::where('user_id', $user->id)->findOrFail($id);

        $validator = Validator::make($request->all(), [
            'name' => 'sometimes|required|string|max:80',
            'variety' => 'sometimes|nullable|string|max:40',
            'stage' => 'sometimes|required|in:semai,vegetatif,panen',
            'planted_at' => 'sometimes|required|date|before_or_equal:'.$this->todayJakarta(),
            'slot_count' => 'sometimes|required|integer|min:1|max:512',
            'rack_position' => 'sometimes|required|string|max:40',
            'device_id' => [
                'sometimes',
                'nullable',
                'integer',
                Rule::exists('devices', 'id')->where('user_id', $user->id),
            ],
            'harvest_days' => 'sometimes|nullable|integer|min:1|max:365',
            'notes' => 'sometimes|nullable|string|max:1000',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Data tanaman tidak valid.',
                'errors' => $validator->errors(),
            ], 422);
        }

        $plant->update($validator->validated());
        return new PlantResource($plant);
    }

    public function destroy(Request $request, string $id)
    {
        $plant = Plant::where('user_id', $request->user()->id)->findOrFail($id);
        $plant->delete();

        return response()->json(['message' => 'Deleted']);
    }

    /** Tandai panen: satu catatan panen + status tanaman menjadi panen. */
    public function harvest(Request $request, string $id)
    {
        $user = $request->user();
        $plant = Plant::where('user_id', $user->id)->findOrFail($id);

        if ($plant->harvested_at !== null) {
            return response()->json([
                'message' => 'Tanaman ini sudah ditandai panen.',
            ], 422);
        }

        $validator = Validator::make($request->all(), [
            'weight_kg' => 'nullable|numeric|min:0|max:10000',
            'note' => 'nullable|string|max:500',
            'harvested_at' => 'nullable|date|before_or_equal:now',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Data panen tidak valid.',
                'errors' => $validator->errors(),
            ], 422);
        }

        $data = $validator->validated();
        $harvestedAt = isset($data['harvested_at'])
            ? \Illuminate\Support\Carbon::parse($data['harvested_at'])
            : now();

        DB::transaction(function () use ($plant, $user, $data, $harvestedAt) {
            Harvest::create([
                'user_id' => $user->id,
                'plant_id' => $plant->id,
                'weight_kg' => $data['weight_kg'] ?? null,
                'note' => $data['note'] ?? null,
                'harvested_at' => $harvestedAt,
            ]);
            $plant->update([
                'harvested_at' => $harvestedAt,
                'stage' => 'panen',
            ]);
        });

        return new PlantResource($plant->refresh());
    }
}
