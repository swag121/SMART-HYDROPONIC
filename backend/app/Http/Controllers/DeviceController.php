<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Device;

class DeviceController extends Controller
{
    /** 
     * Display a listing of the resource.
     */
    public function index()
    {
        $devices = Device::with('user')->get();
        return response()->json($devices);
    }

    /** 
     * Store a newly created resource in storage.
     * ESP32 POST endpoint: /api/devices/register
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string',
            'type' => 'required|string',
            'ip_address' => 'nullable|ip',
            'port' => 'nullable|integer',
        ]);

        $device = Device::create($validated);

        return response()->json($device, 201);
    }

    /** 
     * Display the specified resource.
     */
    public function show(string $id)
    {
        $device = Device::with('user')->findOrFail($id);
        return response()->json($device);
    }

    /** 
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $device = Device::findOrFail($id);
        $validated = $request->validate([
            'status' => 'sometimes|required|in:online,offline,error',
            'ip_address' => 'sometimes|nullable|ip',
            'port' => 'sometimes|nullable|integer',
        ]);

        $device->update($validated);

        return response()->json($device);
    }

    /** 
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        Device::findOrFail($id)->delete();

        return response()->json(['message' => 'Deleted']);
    }
}