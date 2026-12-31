<?php

namespace Tests\Feature;

use App\Models\Employee;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\LazilyRefreshDatabase;
use Tests\TestCase;

/**
 * Feature tests for GET /api/v1/employees.
 *
 * Proves the endpoint contract end to end: envelope shape, exact field set,
 * computed flags under a frozen clock, API-key authentication, empty table,
 * rate limiting, security headers and JSON error envelopes. The full
 * boundary matrix of the rule itself lives in EmployeeServiceTest.
 */
final class EmployeeApiTest extends TestCase
{
    use LazilyRefreshDatabase;

    /** Valid key for the test environment, set in phpunit.xml. */
    private const VALID_API_KEY = 'testing-api-key';

    /** Frozen "today" for deterministic joining dates: 15 June 2026. */
    private const FROZEN_TODAY = '2026-06-15 10:00:00';

    /**
     * Headers every authenticated request in this suite must carry.
     *
     * @return array<string, string>
     */
    private function authenticatedHeaders(): array
    {
        return ['X-API-Key' => self::VALID_API_KEY];
    }

    public function test_lists_employees_with_the_success_envelope_and_computed_flags(): void
    {
        $this->travelTo(CarbonImmutable::parse(self::FROZEN_TODAY, 'Asia/Kolkata'));

        // Alphabetical by name, so data.0..3 is deterministic.
        Employee::factory()->create(['name' => 'Alice Vance', 'joining_date' => '2020-06-15', 'is_active' => true]);
        Employee::factory()->create(['name' => 'Bob Warden', 'joining_date' => '2021-06-14', 'is_active' => true]);
        Employee::factory()->create(['name' => 'Carol Ximenez', 'joining_date' => '2021-06-15', 'is_active' => true]);
        Employee::factory()->create(['name' => 'David Yates', 'joining_date' => '2018-06-15', 'is_active' => false]);

        $response = $this->getJson('/api/v1/employees', $this->authenticatedHeaders());

        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('message', 'Employees fetched successfully.')
            ->assertJsonPath('meta.total', 4)
            ->assertJsonPath('data.0.name', 'Alice Vance')
            ->assertJsonPath('data.0.is_highlighted', true)      // six completed years, active
            ->assertJsonPath('data.0.years_of_service', 6)
            ->assertJsonPath('data.1.is_highlighted', true)      // five years and one day
            ->assertJsonPath('data.1.years_of_service', 5)
            ->assertJsonPath('data.2.is_highlighted', false)     // exactly five years today
            ->assertJsonPath('data.2.years_of_service', 5)
            ->assertJsonPath('data.3.is_highlighted', false)     // long tenure but inactive
            ->assertJsonPath('data.3.years_of_service', 8);

        // The serialized employee is a contract: assert the exact key set.
        $employeeKeys = array_keys($response->json('data.0'));
        sort($employeeKeys);

        $this->assertSame([
            'department',
            'designation',
            'email',
            'employee_code',
            'id',
            'is_active',
            'is_highlighted',
            'joining_date',
            'name',
            'years_of_service',
        ], $employeeKeys);
        $this->assertSame('2020-06-15', $response->json('data.0.joining_date'));
    }

    public function test_returns_401_when_api_key_is_missing(): void
    {
        $response = $this->getJson('/api/v1/employees');

        $response->assertUnauthorized()
            ->assertJsonPath('success', false)
            ->assertJsonPath('message', 'API key is missing. Send it in the X-API-Key header.');
    }

    public function test_returns_401_when_api_key_is_wrong(): void
    {
        $response = $this->getJson('/api/v1/employees', ['X-API-Key' => 'wrong-key']);

        $response->assertUnauthorized()
            ->assertJsonPath('success', false)
            ->assertJsonPath('message', 'API key is invalid.');
    }

    public function test_returns_empty_data_when_table_has_no_employees(): void
    {
        $response = $this->getJson('/api/v1/employees', $this->authenticatedHeaders());

        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data', [])
            ->assertJsonPath('meta.total', 0);
    }

    public function test_returns_429_when_rate_limit_is_exceeded(): void
    {
        // Two requests allowed per key for this test only.
        config()->set('api.rate_limit_per_minute', 2);

        $this->getJson('/api/v1/employees', $this->authenticatedHeaders())->assertOk();
        $this->getJson('/api/v1/employees', $this->authenticatedHeaders())->assertOk();

        $response = $this->getJson('/api/v1/employees', $this->authenticatedHeaders());

        $response->assertTooManyRequests()
            ->assertJsonPath('success', false)
            ->assertJsonPath('message', 'Too many requests. Please slow down.');
    }

    public function test_applies_security_headers_to_api_responses(): void
    {
        $response = $this->getJson('/api/v1/employees', $this->authenticatedHeaders());

        $response->assertOk()
            ->assertHeader('X-Content-Type-Options', 'nosniff')
            ->assertHeader('X-Frame-Options', 'DENY')
            ->assertHeader('Referrer-Policy', 'no-referrer')
            ->assertHeader('Cache-Control', 'no-store, private');
    }

    public function test_returns_404_in_json_envelope_for_unknown_api_path(): void
    {
        $response = $this->getJson('/api/v1/unknown-path', $this->authenticatedHeaders());

        $response->assertNotFound()
            ->assertJsonPath('success', false)
            ->assertJsonPath('message', 'Resource not found.');
    }

    public function test_returns_405_when_method_is_not_get(): void
    {
        $response = $this->postJson('/api/v1/employees', [], $this->authenticatedHeaders());

        $response->assertMethodNotAllowed()
            ->assertJsonPath('success', false)
            ->assertJsonPath('message', 'HTTP method not allowed. This API is read-only.');
    }
}
