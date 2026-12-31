<?php

namespace App\Http\Resources;

use App\Models\Employee;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Maps an Employee into the public JSON shape of the API.
 *
 * A pure mapper: it reads raw columns plus the two attributes computed by
 * EmployeeService (is_highlighted, years_of_service) and returns only the
 * fields the Flutter client needs - no timestamps, no internals, no
 * re-implemented business logic.
 *
 * Called by EmployeeController::index via EmployeeResource::collection().
 *
 * @property Employee $resource
 */
class EmployeeResource extends JsonResource
{
    /**
     * Transform the employee into an array with snake_case JSON keys.
     *
     * @return array<string, mixed> The public employee representation.
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->resource->id,
            'employee_code' => $this->resource->employee_code,
            'name' => $this->resource->name,
            'email' => $this->resource->email,
            'designation' => $this->resource->designation,
            'department' => $this->resource->department,
            'joining_date' => $this->resource->joining_date->format('Y-m-d'),
            'is_active' => $this->resource->is_active,
            // Computed by EmployeeService; the client never derives these.
            'is_highlighted' => (bool) $this->resource->is_highlighted,
            'years_of_service' => (int) $this->resource->years_of_service,
        ];
    }
}
