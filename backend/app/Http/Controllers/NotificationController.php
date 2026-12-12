<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Notification;

class NotificationController extends Controller
{
    /**
     * Daftar notifikasi milik pengguna yang sedang login.
     */
    public function index(Request $request)
    {
        return response()->json(
            $request->user()->notifications()
                ->orderByDesc('created_at')->orderByDesc('id')->get()
        );
    }

    /**
     * Detail satu notifikasi milik pengguna.
     */
    public function show(Request $request, string $id)
    {
        return response()->json($this->owned($request, $id));
    }

    /**
     * Tandai notifikasi milik pengguna sudah dibaca.
     */
    public function markRead(Request $request, string $id)
    {
        $notification = $this->owned($request, $id);
        $notification->update(['read' => true]);

        return response()->json($notification);
    }

    /**
     * Hapus notifikasi milik pengguna.
     */
    public function destroy(Request $request, string $id)
    {
        $this->owned($request, $id)->delete();

        return response()->json(['message' => 'Deleted']);
    }

    /**
     * Notifikasi hanya bisa diakses pemiliknya; ID saja tidak cukup.
     */
    private function owned(Request $request, string $id): Notification
    {
        return $request->user()->notifications()->findOrFail($id);
    }
}
