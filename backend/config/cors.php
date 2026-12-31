<?php

// CORS policy for the Employee API. HandleCors (global middleware) reads this.
// Native Flutter apps are not restricted by CORS; these settings exist so any
// future browser client is limited to explicitly allowed origins.

return [

    'paths' => ['api/*'],

    'allowed_methods' => ['GET'],

    // Origins from config('api.allowed_origins') (CORS_ALLOWED_ORIGINS in .env).
    'allowed_origins' => config('api.allowed_origins', []),

    'allowed_origins_patterns' => [],

    // Only the auth header the API actually uses.
    'allowed_headers' => ['X-API-Key', 'Accept', 'Content-Type'],

    'exposed_headers' => [],

    'max_age' => 0,

    'supports_credentials' => false,
];
