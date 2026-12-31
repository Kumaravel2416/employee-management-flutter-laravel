<?php

namespace Tests\Unit;

use App\Models\Employee;
use App\Services\EmployeeService;
use Carbon\CarbonImmutable;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * Unit tests for the 5-year highlight rule in EmployeeService.
 *
 * Extends the Laravel TestCase (not the plain PHPUnit one) because the
 * service reads its timezone from config('app.timezone'); it never touches
 * the database - every employee is built with factory()->make().
 *
 * Time is frozen with travelTo() so the results below are true on any day
 * the suite runs (SPEC.md §5.2, §5.3).
 */
final class EmployeeServiceTest extends TestCase
{
    /** Frozen "today" for the rule matrix: 15 June 2026, 10:00 IST. */
    private const FROZEN_TODAY = '2026-06-15 10:00:00';

    private EmployeeService $employeeService;

    /**
     * Create the service under test with the application booted.
     */
    protected function setUp(): void
    {
        parent::setUp();

        $this->employeeService = new EmployeeService;
    }

    /**
     * Restore the real clock so later tests in the suite are unaffected.
     */
    protected function tearDown(): void
    {
        $this->travelBack();

        parent::tearDown();
    }

    /**
     * Boundary matrix for the highlight rule (SPEC.md §5.2). Each row states
     * its difference so a failure names the exact case.
     *
     * @return array<string, array{string, bool, bool, int}>
     */
    public static function highlightRuleProvider(): array
    {
        return [
            'four completed years is not highlighted' => ['2022-06-15', true, false, 4],
            'exactly five years today is not highlighted' => ['2021-06-15', true, false, 5],
            'five years and one day is highlighted' => ['2021-06-14', true, true, 5],
            'six completed years is highlighted' => ['2020-06-15', true, true, 6],
            'less than a year reports zero completed years' => ['2026-03-15', true, false, 0],
            'inactive with eight completed years is not highlighted' => ['2018-06-15', false, false, 8],
            'inactive with six and a half years is not highlighted' => ['2019-12-15', false, false, 6],
        ];
    }

    #[DataProvider('highlightRuleProvider')]
    public function test_highlight_rule_returns_expected_result(
        string $joiningDate,
        bool $isActive,
        bool $expectedHighlighted,
        int $expectedYears,
    ): void {
        $this->travelTo($this->frozenToday());

        $employee = $this->makeEmployee($joiningDate, $isActive);

        $this->assertSame(
            $expectedHighlighted,
            $this->employeeService->isEligibleForHighlight($employee),
            sprintf('is_highlighted for a %s joiner (active: %s)', $joiningDate, $isActive ? 'yes' : 'no'),
        );
        $this->assertSame(
            $expectedYears,
            $this->employeeService->calculateYearsOfService($employee),
            sprintf('years_of_service for a %s joiner', $joiningDate),
        );
    }

    public function test_highlight_cutoff_date_is_five_years_before_today(): void
    {
        $this->travelTo($this->frozenToday());

        $this->assertSame(
            '2021-06-15',
            $this->employeeService->getHighlightCutoffDate()->toDateString(),
        );
    }

    public function test_leap_day_joiner_is_not_highlighted_on_28_february_2025(): void
    {
        $this->travelTo(CarbonImmutable::parse('2025-02-28 10:00:00', 'Asia/Kolkata'));

        $employee = $this->makeEmployee('2020-02-29', true);

        $this->assertFalse($this->employeeService->isEligibleForHighlight($employee));
        $this->assertSame(4, $this->employeeService->calculateYearsOfService($employee));
    }

    public function test_leap_day_joiner_is_highlighted_on_1_march_2025(): void
    {
        $this->travelTo(CarbonImmutable::parse('2025-03-01 10:00:00', 'Asia/Kolkata'));

        $employee = $this->makeEmployee('2020-02-29', true);

        $this->assertTrue($this->employeeService->isEligibleForHighlight($employee));
        $this->assertSame(5, $this->employeeService->calculateYearsOfService($employee));
    }

    public function test_joiner_one_day_short_of_five_years_on_leap_day_today_is_highlighted(): void
    {
        // Today is itself a leap day. PHP/Carbon overflow makes the cutoff
        // 2019-03-01, so an employee who joined 2019-02-28 has completed five
        // whole years plus one day and must be highlighted (SPEC.md §5.3).
        $this->travelTo(CarbonImmutable::parse('2024-02-29 10:00:00', 'Asia/Kolkata'));

        $employee = $this->makeEmployee('2019-02-28', true);

        $this->assertTrue($this->employeeService->isEligibleForHighlight($employee));
        $this->assertSame(5, $this->employeeService->calculateYearsOfService($employee));
    }

    /**
     * Build an in-memory employee with the given facts.
     *
     * @param  string  $joiningDate  Joining date as Y-m-d.
     * @param  bool  $isActive  Employment status.
     */
    private function makeEmployee(string $joiningDate, bool $isActive): Employee
    {
        return Employee::factory()->make([
            'joining_date' => $joiningDate,
            'is_active' => $isActive,
        ]);
    }

    /**
     * The frozen clock value used by the rule matrix, pinned to IST so the
     * test is independent of the machine's timezone.
     */
    private function frozenToday(): CarbonImmutable
    {
        return CarbonImmutable::parse(self::FROZEN_TODAY, 'Asia/Kolkata');
    }
}
