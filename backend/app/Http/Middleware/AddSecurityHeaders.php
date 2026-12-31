<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Adds hardening headers to every API response.
 *
 * nosniff and DENY stop content-type sniffing and clickjacking on any
 * browser-based client; no-store keeps employee data out of shared caches.
 * Cheap defense in depth for a read-only JSON API.
 *
 * Registered as the "security_headers" alias on the /api/v1 routes.
 */
class AddSecurityHeaders
{
    /**
     * Handle a request and decorate the outgoing response.
     *
     * @param  Closure(Request): Response  $next  The next pipeline step.
     */
    public function handle(Request $request, Closure $next): Response
    {
        $response = $next($request);

        $response->headers->set('X-Content-Type-Options', 'nosniff');
        $response->headers->set('X-Frame-Options', 'DENY');
        $response->headers->set('Referrer-Policy', 'no-referrer');
        $response->headers->set('Cache-Control', 'no-store, private');

        return $response;
    }
}
