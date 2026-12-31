<?php

namespace App\Services;

use App\Models\Employee;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;

/**
 * Employee business logic - the single source of truth for the 5-year rule.
 *
 * Every derived value shown by the API (is_highlighted, years_of_service) is
 * produced here. The controller, API resource and seeder never re-implement
 * the rule, and the Flutter client only reads the computed flags.
 *
 * Called by App\Http\Controllers\Api\V1\EmployeeController and by the unit and
 * feature test suites.
 */
class EmployeeService
{
    /** Employees are highlighted after MORE THAN this many completed years. */
    public const HIGHLIGHT_YEARS_OF_SERVICE = 5;

    /**
     * Fetch all employees, decorated with the computed API attributes.
     *
     * Each model gains in-memory is_highlighted and years_of_service values so
     * EmployeeResource can stay a dumb mapper. Models are never persisted here,
     * which keeps this method side-effect free.
     *
     * @return Collection<int, Employee> All employees ordered by name (A→Z).
     */
    public function getAllEmployees(): Collection
    {
        $employees = Employee::query()
            ->orderBy('name')
            ->get();

        $employees->each(function (Employee $employee): void {
            $employee->setAttribute(
                'is_highlighted',
                $this->isEligibleForHighlight($employee),
            );
            $employee->setAttribute(
                'years_of_service',
                $this->calculateYearsOfService($employee),
            );
        });

        return $employees;
    }

    /**
     * The 5-year highlight rule.
     *
     * An employee is highlighted when they are active AND joined strictly
     * before today minus 5 years. Strict comparison means exactly 5 completed
     * years today is NOT highlighted, while 5 years plus 1 day is.
     *
     * Input: a persisted or in-memory Employee. Output: true when eligible.
     */
    public function isEligibleForHighlight(Employee $employee): bool
    {
        return $employee->is_active
            && $employee->joining_date->isBefore($this->getHighlightCutoffDate());
    }

    /**
     * Completed whole years between joining_date and today (Asia/Kolkata).
     *
     * Uses calendar diff so partial years never round up: 4 years and 11
     * months is 4, not 5. Consistent with the highlight rule on every
     * boundary, including leap-day joiners (see SPEC.md §5.3).
     *
     * Input: an Employee. Output: a non-negative whole-year count.
     */
    public function calculateYearsOfService(Employee $employee): int
    {
        $today = CarbonImmutable::today($this->appTimezone());

        return (int) $employee->joining_date->diff($today)->y;
    }

    /**
     * Latest joining date that still qualifies for the highlight.
     *
     * Computed from today backwards (today − 5 years) so a February 29
     * joining date can never overflow the calendar. "Today" is resolved in
     * the application timezone (Asia/Kolkata) and is test-freezable via
     * CarbonImmutable::setTestNow().
     */
    public function getHighlightCutoffDate(): CarbonImmutable
    {
        return CarbonImmutable::today($this->appTimezone())
            ->subYears(self::HIGHLIGHT_YEARS_OF_SERVICE);
    }

    /**
     * Application timezone used for every "today" calculation, so the rule
     * flips at midnight IST regardless of the server's hardware clock.
     */
    private function appTimezone(): string
    {
        return (string) config('app.timezone');
    }
}
