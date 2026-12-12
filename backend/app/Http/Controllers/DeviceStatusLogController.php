<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\DeviceStatusLog;

class DeviceStatusLogController extends Controller
{
    /**
     * Riwayat status perangkat milik pengguna yang login.
     */
    public function index(Request $request)
    {
        $logs = DeviceStatusLog::whereHas(
            'device',
            fn ($q) => $q->where('user_id', $request->user()->id)
        )
            ->when($request->query('device_id'), fn ($q, $id) => $q->where('device_id', $id))
            ->orderByDesc('logged_at')
            ->take(100)
            ->get();

        return response()->json($logs);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        //
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        //
    }
}
