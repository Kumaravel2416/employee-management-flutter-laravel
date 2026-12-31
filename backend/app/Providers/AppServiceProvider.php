<?php

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

/**
 * Application-wide bootstrapping for the Employee API.
 *
 * Registers the "api" rate limiter used by routes/api.php. Kept here (rather
 * than in a route file) because it is cross-cutting infrastructure, not
 * routing concern.
 */
class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        $this->configureRateLimiting();
    }

    /**
     * Allow a fixed number of requests per minute, counted per API key (or
     * per IP when the key is absent, so unknown callers are limited too).
     *
     * The limit comes from config('api.rate_limit_per_minute') so tests can
     * lower it and hammer the endpoint to prove 429 behaviour quickly.
     */
    private function configureRateLimiting(): void
    {
        RateLimiter::for('api', function (Request $request) {
            $identifier = $request->header('X-API-Key') ?? $request->ip();

            return Limit::perMinute((int) config('api.rate_limit_per_minute'))
                ->by($identifier);
        });
    }
}
