<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

/**
 * Employee model mapped to the "employees" table.
 *
 * Persists the raw HR facts only (identity, joining date, status). The derived
 * display values - is_highlighted and years_of_service - are computed by
 * App\Services\EmployeeService so the business rule lives in exactly one place.
 *
 * Typical callers: EmployeeService (reads), EmployeeFactory/EmployeeSeeder (writes).
 */
class Employee extends Model
{
    /** @use HasFactory<EmployeeFactory> Allows Employee::factory() in seeders and tests. */
    use HasFactory;

    /**
     * Columns mass-assignable via factory or seeder. Everything else
     * (id, timestamps) is managed by the framework.
     *
     * @var list<string>
     */
    protected $fillable = [
        'employee_code',
        'name',
        'email',
        'designation',
        'department',
        'joining_date',
        'is_active',
    ];

    /**
     * Attribute casts. joining_date becomes an immutable Carbon date so
     * accidental mutations cannot silently corrupt business-rule input.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'joining_date' => 'immutable_date:Y-m-d',
            'is_active' => 'boolean',
        ];
    }
}
