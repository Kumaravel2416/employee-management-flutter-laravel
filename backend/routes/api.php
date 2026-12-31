<?php

use App\Http\Controllers\Api\V1\EmployeeController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Employee API (v1) - read-only
|--------------------------------------------------------------------------
| The only exposed capability is listing employees. Every write verb is
| deliberately absent: there is no admin, no login, no CRUD (SPEC.md §2.2).
| Middleware order: rate limit first (cheap counters), then the API key
| check, then security headers on whatever response comes out.
*/

Route::prefix('v1')
    ->middleware(['throttle:api', 'auth.api_key', 'security_headers'])
    ->group(function (): void {
        Route::get('/employees', [EmployeeController::class, 'index'])
            ->name('api.v1.employees.index');
    });
