<?php

// Application-specific settings for the read-only Employee API.
// Values come from .env so they differ per environment and are never committed.

return [

    // Key clients must send in the X-API-Key header. Checked by
    // App\Http\Middleware\EnsureValidApiKey using a timing-safe comparison.
    'key' => env('EMPLOYEE_API_KEY'),

    // Requests per minute allowed per API key (RateLimiter "api", see
    // AppServiceProvider::boot). Kept low enough to blunt abuse, high
    // enough for a normal list screen plus pull-to-refresh.
    'rate_limit_per_minute' => env('API_RATE_LIMIT_PER_MINUTE', 60),

    // Comma-separated allow-list of origins that may call this API from a
    // browser (CORS). Native mobile apps are not subject to CORS; this list
    // exists for defense in depth and any future web client. Empty = no origin.
    'allowed_origins' => array_filter(
        array_map(
            static fn (string $origin): string => trim($origin),
            explode(',', (string) env('CORS_ALLOWED_ORIGINS', '')),
        ),
    ),
];
