<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// Status online hanya boleh dari heartbeat/ingest; baris yang berhenti
// mengirim diturunkan menjadi offline tanpa menunggu request berikutnya.
Schedule::command('devices:mark-offline')->everyMinute();
