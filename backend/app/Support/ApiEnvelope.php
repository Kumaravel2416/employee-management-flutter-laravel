<?php

namespace App\Support;

use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;
use Symfony\Component\HttpKernel\Exception\MethodNotAllowedHttpException;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Throwable;

/**
 * Builds the API's JSON envelopes (SPEC.md §6) from one place.
 *
 * The success envelope is used by EmployeeController; the error envelope is
 * shared by the API-key middleware and the global exception renderer so each
 * error path returns exactly the same {success, message} shape with a safe,
 * client-actionable message.
 */
final class ApiEnvelope
{
    /**
     * Success envelope: {success: true, message, data, meta}.
     *
     * @param  array<string, mixed>|JsonSerializable  $data  The payload (usually a resource collection).
     * @param  array<string, mixed>  $meta  Response metadata, e.g. ['total' => 20].
     */
    public static function success(string $message, mixed $data, array $meta): JsonResponse
    {
        return response()->json([
            'success' => true,
            'message' => $message,
            'data' => $data,
            'meta' => $meta,
        ]);
    }

    /**
     * Error envelope: {success: false, message} with the given HTTP status.
     */
    public static function error(string $message, int $status): JsonResponse
    {
        return response()->json([
            'success' => false,
            'message' => $message,
        ], $status);
    }

    /**
     * Map an exception to the HTTP status its envelope should carry.
     *
     * Called only for API paths. Routing failures keep their specific codes;
     * framework HTTP responses (throttling, authentication) report their own
     * status; anything unexpected becomes a 500.
     */
    public static function statusFor(Throwable $exception): int
    {
        return match (true) {
            $exception instanceof NotFoundHttpException => 404,
            $exception instanceof MethodNotAllowedHttpException => 405,
            $exception instanceof HttpResponseException => $exception->getResponse()->getStatusCode(),
            $exception instanceof HttpExceptionInterface => $exception->getStatusCode(),
            $exception->getCode() >= 400 && $exception->getCode() <= 599 => (int) $exception->getCode(),
            default => 500,
        };
    }

    /**
     * Choose a safe, client-actionable message for the status.
     *
     * Only well-known statuses reuse the exception's own text; 500 always
     * returns the same generic sentence so internals and stack traces can
     * never reach a client, regardless of APP_DEBUG.
     */
    public static function messageFor(int $status, Throwable $exception): string
    {
        $message = $exception->getMessage();

        return match ($status) {
            404 => 'Resource not found.',
            405 => 'HTTP method not allowed. This API is read-only.',
            429 => 'Too many requests. Please slow down.',
            500 => 'Server error. Please try again later.',
            default => $message !== '' ? $message : 'Unexpected error.',
        };
    }

    /**
     * Convenience wrapper: envelope for an exception with a safe status/message.
     */
    public static function errorFor(Throwable $exception): JsonResponse
    {
        $status = self::statusFor($exception);

        return self::error(self::messageFor($status, $exception), $status);
    }

    /**
     * Whether the request targets the API area, used by the exception
     * renderer to decide between JSON and the default HTML handler.
     */
    public static function isApiRequest(Request $request): bool
    {
        return $request->is('api/*') || $request->expectsJson();
    }

    /**
     * Prevent instantiation; every member is static by design.
     */
    private function __construct()
    {
        //
    }
}
