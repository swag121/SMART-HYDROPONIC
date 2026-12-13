<?php

namespace App\Http\Controllers;

use App\Http\Resources\HarvestResource;
use App\Models\Harvest;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

/** Catatan panen milik pengguna; sumber angka `laporan panen.png`. */
class HarvestController extends Controller
{
    public function index(Request $request)
    {
        $validator = Validator::make($request->query(), [
            'from' => 'nullable|date',
            'to' => 'nullable|date',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Rentang tanggal tidak valid.',
                'errors' => $validator->errors(),
            ], 422);
        }

        // Batas hari dihitung di zona petani, lalu dibandingkan dengan
        // timestamp UTC yang tersimpan.
        $tz = 'Asia/Jakarta';
        $toLocal = $request->filled('to')
            ? \Illuminate\Support\Carbon::parse($request->query('to'), $tz)->endOfDay()
            : now($tz)->endOfDay();
        $fromLocal = $request->filled('from')
            ? \Illuminate\Support\Carbon::parse($request->query('from'), $tz)->startOfDay()
            : $toLocal->copy()->subDays(29)->startOfDay();

        if ($fromLocal->greaterThan($toLocal)) {
            return response()->json([
                'message' => 'Tanggal awal harus sebelum tanggal akhir.',
            ], 422);
        }

        $from = $fromLocal->utc();
        $to = $toLocal->utc();

        $rows = Harvest::with('plant:id,name,planted_at')
            ->where('user_id', $request->user()->id)
            ->whereBetween('harvested_at', [$from, $to])
            ->orderByDesc('harvested_at')
            ->get();

        return HarvestResource::collection($rows);
    }
}
