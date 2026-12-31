<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\EmployeeResource;
use App\Services\EmployeeService;
use App\Support\ApiEnvelope;
use Illuminate\Http\JsonResponse;

/**
 * Thin read-only controller for the employees endpoint.
 *
 * Contains no business logic: it delegates to EmployeeService and wraps the
 * result in the standard success envelope. The only route is GET /api/v1/employees.
 */
class EmployeeController extends Controller
{
    /**
     * Create the controller, injecting the service that owns all rules.
     */
    public function __construct(
        private readonly EmployeeService $employeeService,
    ) {}

    /**
     * GET /api/v1/employees - list every employee with computed flags.
     *
     * Chain: Flutter screen -> EmployeeBloc -> EmployeeRepository ->
     * EmployeeApiService -> HTTP -> this action -> EmployeeService ->
     * EmployeeResource collection -> success envelope.
     *
     * Request: no body; X-API-Key header verified by middleware.
     * Response: 200 {success, message, data: EmployeeResource[], meta: {total}}
     * Errors: 401 bad key, 429 rate limited, 500 server error (JSON envelope).
     */
    public function index(): JsonResponse
    {
        $employees = $this->employeeService->getAllEmployees();

        return ApiEnvelope::success(
            'Employees fetched successfully.',
            EmployeeResource::collection($employees),
            ['total' => $employees->count()],
        );
    }
}
