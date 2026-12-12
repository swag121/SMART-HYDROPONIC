<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Notification;

class NotificationController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        return response()->json(
            Notification::orderByDesc('created_at')->orderByDesc('id')->get()
        );
    }

    /**
     * Detail satu notifikasi.
     */
    public function show(string $id)
    {
        return response()->json(Notification::findOrFail($id));
    }

    /**
     * Tandai notifikasi sudah dibaca.
     */
    public function markRead(string $id)
    {
        $notification = Notification::findOrFail($id);
        $notification->update(['read' => true]);

        return response()->json($notification);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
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
