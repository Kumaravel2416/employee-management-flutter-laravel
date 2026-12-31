<?php

namespace App\Http\Middleware;

use App\Support\ApiEnvelope;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Rejects API requests without a valid X-API-Key header.
 *
 * The expected key lives in .env (EMPLOYEE_API_KEY) via config('api.key') and
 * is compared with hash_equals so the check is timing-safe. Missing and wrong
 * keys both answer 401 in the standard error envelope, with distinct messages
 * so a legitimate client can tell configuration problems from typos.
 *
 * Registered as the "auth.api_key" alias and applied to every /api/v1 route.
 */
class EnsureValidApiKey
{
    /**
     * Handle an incoming request and verify its API key.
     *
     * @param  Closure(Request): Response  $next  The next pipeline step.
     */
    public function handle(Request $request, Closure $next): Response
    {
        $providedKey = $request->header('X-API-Key');

        if ($providedKey === null || $providedKey === '') {
            return ApiEnvelope::error(
                'API key is missing. Send it in the X-API-Key header.',
                Response::HTTP_UNAUTHORIZED,
            );
        }

        $expectedKey = (string) config('api.key');

        if ($expectedKey === '' || ! hash_equals($expectedKey, (string) $providedKey)) {
            return ApiEnvelope::error('API key is invalid.', Response::HTTP_UNAUTHORIZED);
        }

        return $next($request);
    }
}
