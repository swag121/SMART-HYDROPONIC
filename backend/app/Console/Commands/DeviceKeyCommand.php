<?php

namespace App\Console\Commands;

use App\Models\Device;
use Illuminate\Console\Command;

/**
 * Satu-satunya jalan mengeluarkan kredensial perangkat dalam bentuk plaintext.
 * Sengaja bukan endpoint API: key tidak boleh masuk response/log/Git.
 */
class DeviceKeyCommand extends Command
{
    protected $signature = 'device:key {device : ID perangkat} {--revoke : Cabut kredensial yang ada}';

    protected $description = 'Terbitkan (rotasi) atau cabut kredensial API sebuah perangkat';

    public function handle(): int
    {
        $device = Device::find($this->argument('device'));

        if (! $device) {
            $this->error('Perangkat tidak ditemukan.');

            return self::FAILURE;
        }

        if ($this->option('revoke')) {
            $device->revokeApiKey();
            $this->info("Kredensial perangkat #{$device->id} dicabut.");

            return self::SUCCESS;
        }

        $key = $device->issueApiKey();

        $this->info("Kredensial baru perangkat #{$device->id} ({$device->name}).");
        $this->line($key);
        $this->warn('Simpan sekarang: hanya hash yang tersimpan, key tidak bisa ditampilkan ulang.');

        return self::SUCCESS;
    }
}
