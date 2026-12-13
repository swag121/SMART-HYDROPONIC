<?php

namespace App\Http\Controllers;

use App\Models\Schedule;
use App\Models\Device;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class ScheduleController extends Controller
{
    /** Display a listing of the resource. */
    public function index(Request $request)
    {
        $user = $request->user();
        $schedules = Schedule::with('device')->whereHas('device', function ($query) use ($user) {
            $query->where('user_id', $user->id);
        })->get();
        return response()->json($schedules);
    }

    /** Store a newly created resource in storage. */
    public function store(Request $request)
    {
        $user = $request->user();

        $validator = Validator::make($request->all(), [
            'device_id' => 'required|integer|exists:devices,id',
            'name' => 'required|string|max:255',
            'cron_expression' => 'required|string',
            'duration_minutes' => 'sometimes|integer|min:1|max:1440',
            'is_active' => 'boolean',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        // Check device ownership
        $device = Device::find($request->device_id);
        if ($device->user_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $schedule = Schedule::create($validator->validated());
        return response()->json($schedule, 201);
    }

    /** Display the specified resource. */
    public function show(Request $request, $id)
    {
        $user = $request->user();
        $schedule = Schedule::with('device')->findOrFail($id);

        // Check device ownership
        if ($schedule->device->user_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        return response()->json($schedule);
    }

    /** Update the specified resource in storage. */
    public function update(Request $request, $id)
    {
        $user = $request->user();
        $schedule = Schedule::findOrFail($id);

        // Check device ownership
        if ($schedule->device->user_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $validator = Validator::make($request->all(), [
            'name' => 'sometimes|required|string|max:255',
            'cron_expression' => 'sometimes|required|string',
            'duration_minutes' => 'sometimes|integer|min:1|max:1440',
            'is_active' => 'sometimes|boolean',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $schedule->update($validator->validated());
        return response()->json($schedule);
    }

    /** Remove the specified resource from storage. */
    public function destroy(Request $request, $id)
    {
        $user = $request->user();
        $schedule = Schedule::findOrFail($id);

        // Check device ownership
        if ($schedule->device->user_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $schedule->delete();
        return response()->json(['message' => 'Deleted']);
    }
}