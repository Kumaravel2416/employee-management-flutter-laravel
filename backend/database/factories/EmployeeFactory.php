<?php

namespace Database\Factories;

use App\Models\Employee;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * Model factory for App\Models\Employee.
 *
 * Generates realistic random employees for automated tests (feature tests
 * never rely on the demo seeder). Tenure and status are always overridden by
 * the test so the 5-year rule is exercised deterministically with a frozen clock.
 *
 * @extends Factory<Employee>
 */
class EmployeeFactory extends Factory
{
    /**
     * Default attribute set: a plausible fictional employee who joined
     * within the last five years (not highlighted) and is active.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        $firstName = fake()->firstName();
        $lastName = fake()->lastName();

        return [
            'employee_code' => 'EMP-'.str_pad((string) fake()->unique()->numberBetween(1, 99999), 5, '0', STR_PAD_LEFT),
            'name' => $firstName.' '.$lastName,
            'email' => strtolower($firstName.'.'.$lastName).'@nimbusforge.in',
            'designation' => fake()->randomElement([
                'Software Engineer',
                'Senior Software Engineer',
                'QA Analyst',
                'UX Designer',
                'Product Manager',
                'Support Associate',
            ]),
            'department' => fake()->randomElement([
                'Engineering',
                'Design',
                'Product',
                'Quality Assurance',
                'Customer Support',
            ]),
            'joining_date' => fake()->dateTimeBetween('-5 years', 'now')->format('Y-m-d'),
            'is_active' => true,
        ];
    }

    /**
     * Inactive employee state, used to prove status beats tenure.
     */
    public function inactive(): static
    {
        return $this->state(fn (): array => ['is_active' => false]);
    }
}
