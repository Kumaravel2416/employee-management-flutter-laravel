<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

/**
 * Main seeder entry point run by "php artisan db:seed" and by
 * "php artisan migrate --seed". Delegates to EmployeeSeeder, the only
 * dataset this assessment needs.
 */
class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $this->call([
            EmployeeSeeder::class,
        ]);
    }
}
