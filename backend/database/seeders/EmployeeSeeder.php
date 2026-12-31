<?php

namespace Database\Seeders;

use App\Models\Employee;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;

/**
 * Seeds 20 realistic fictional employees of "NimbusForge Technologies".
 *
 * The rows deliberately cover every business-rule bucket (SPEC.md §4.2):
 * active above/below/exactly 5 years, inactive above/below 5 years, a
 * 5-years-plus-1-day case and a leap-day joiner. Dates are relative to today
 * so the demo stays meaningful whenever it is seeded.
 */
class EmployeeSeeder extends Seeder
{
    /**
     * Run the seeder: truncate and insert the 20 demo employees.
     */
    public function run(): void
    {
        // Re-seeding starts clean so employee_code/email stay unique.
        Employee::query()->truncate();

        $today = CarbonImmutable::today((string) config('app.timezone'));

        $rows = [
            // [name, designation, department, joining_date, is_active]
            // --- Active, more than 5 years (highlighted) ---
            ['Aarav Sharma', 'Senior Software Engineer', 'Engineering', $today->subYears(10), true],
            ['Priya Nair', 'Engineering Manager', 'Engineering', $today->subYears(8), true],
            ['Rohan Mehta', 'Product Manager', 'Product', $today->subYears(7)->subMonths(3), true],
            ['Sneha Iyer', 'UX Designer', 'Design', $today->subYears(6)->subMonths(6), true],
            // Leap-day joiner: Feb 29 only exists in leap years, so this one
            // date is fixed (SPEC.md §13.4). By any date in 2026 he is past
            // 5 years of service and therefore highlighted.
            ['Vikram Singh', 'Staff Engineer', 'Engineering', CarbonImmutable::parse('2020-02-29'), true],
            ['Ananya Rao', 'QA Analyst', 'Quality Assurance', $today->subYears(6), true],
            // Exactly 5 years and 1 day: the first day the rule applies.
            ['Karthik Menon', 'Delivery Manager', 'Operations', $today->subYears(5)->subDay(), true],
            ['Lakshmi Venkatesan', 'Senior Software Engineer', 'Engineering', $today->subYears(15), true],
            // --- Active, exactly 5 years today (NOT highlighted) ---
            ['Divya Krishnan', 'Financial Analyst', 'Finance', $today->subYears(5), true],
            // --- Active, under 5 years (not highlighted) ---
            ['Arjun Pillai', 'Software Engineer', 'Engineering', $today->subYears(4)->subMonths(11), true],
            ['Meera Joshi', 'Marketing Specialist', 'Marketing', $today->subYears(4), true],
            ['Aditya Verma', 'Support Associate', 'Customer Support', $today->subYears(2), true],
            ['Kavya Reddy', 'HR Executive', 'Human Resources', $today->subYears(1), true],
            ['Nisha Agarwal', 'Business Analyst', 'Product', $today->subMonths(3), true],
            ['Rahul Kulkarni', 'Staff Engineer', 'Engineering', $today->subYears(2), true],
            // --- Inactive, more than 5 years (tenure alone never highlights) ---
            ['Sanjay Gupta', 'Operations Lead', 'Operations', $today->subYears(9), false],
            ['Ritu Bansal', 'Sales Executive', 'Sales', $today->subYears(6)->subMonths(2), false],
            ['Deepak Chauhan', 'Engineering Manager', 'Engineering', $today->subYears(12), false],
            // --- Inactive, under 5 years ---
            ['Pooja Desai', 'Software Engineer', 'Engineering', $today->subYears(3), false],
            ['Manish Tiwari', 'Marketing Specialist', 'Marketing', $today->subYears(1)->subMonths(6), false],
        ];

        foreach ($rows as $index => [$name, $designation, $department, $joiningDate, $isActive]) {
            Employee::query()->create([
                'employee_code' => 'EMP-'.(1001 + $index),
                'name' => $name,
                'email' => str_replace(' ', '.', strtolower($name)).'@nimbusforge.in',
                'designation' => $designation,
                'department' => $department,
                'joining_date' => $joiningDate->toDateString(),
                'is_active' => $isActive,
            ]);
        }
    }
}
