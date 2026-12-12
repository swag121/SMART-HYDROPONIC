<?php

return [
    // Minimum gap between two alerts for the same device + sensor + condition.
    'cooldown_minutes' => (int) env('NOTIFICATION_COOLDOWN_MINUTES', 10),

    // Stored readings older than this (delayed ESP32 sync) never raise alerts.
    'stale_after_minutes' => (int) env('NOTIFICATION_STALE_AFTER_MINUTES', 15),
];
