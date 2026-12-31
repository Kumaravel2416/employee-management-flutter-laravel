<?php

use App\Http\Middleware\AddSecurityHeaders;
use App\Http\Middleware\EnsureValidApiKey;
use App\Support\ApiEnvelope;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // Aliases keep routes/api.php short and self-documenting.
        $middleware->alias([
            'auth.api_key' => EnsureValidApiKey::class,
            'security_headers' => AddSecurityHeaders::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        // Every error from the API area answers with the documented
        // {success: false, message} envelope (SPEC.md §6.3) instead of an
        // HTML page. ApiEnvelope guarantees 500s always use a generic
        // message, so internals never leak regardless of APP_DEBUG.
        $exceptions->render(function (Throwable $exception, Request $request) {
            if (! ApiEnvelope::isApiRequest($request)) {
                return null; // Let non-API requests use the default handler.
            }

            return ApiEnvelope::errorFor($exception);
        });
    })
    ->create();
