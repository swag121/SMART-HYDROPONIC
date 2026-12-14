<?php

namespace App\Console\Commands;

use App\Models\Device;
use Illuminate\Console\Command;

/**
 * Turunkan status perangkat yang berhenti heartbeat. Dipanggil scheduler tiap
 * menit; ambangnya satu konstanta di model (5 menit = 5 heartbeat terlewat).
 */
class MarkDevicesOffline extends Command
{
    protected $signature = 'devices:mark-offline';

    protected $description = 'Tandai offline perangkat yang last_seen-nya lewat batas';

    public function handle(): int
    {
        $cutoff = now()->subMinutes(Device::OFFLINE_AFTER_MINUTES);

        $count = Device::where('status', 'online')
            ->where(fn ($q) => $q->whereNull('last_seen')->orWhere('last_seen', '<', $cutoff))
            ->update(['status' => 'offline']);

        $this->info("{$count} perangkat ditandai offline.");

        return self::SUCCESS;
    }
}
