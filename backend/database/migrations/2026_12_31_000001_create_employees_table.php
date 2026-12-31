<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Creates the employees table (see SPEC.md §4.1).
 *
 * Columns map one-to-one to the HR facts; derived values are never stored.
 * employee_code and email are unique so seeders and future imports fail
 * loudly on duplicates.
 */
return new class extends Migration
{
    /**
     * Run the migration: create the table with its columns and constraints.
     */
    public function up(): void
    {
        Schema::create('employees', function (Blueprint $table): void {
            $table->id();
            $table->string('employee_code', 20)->unique();
            $table->string('name');
            $table->string('email')->unique();
            $table->string('designation');
            $table->string('department');
            $table->date('joining_date');
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migration: drop the table.
     */
    public function down(): void
    {
        Schema::dropIfExists('employees');
    }
};
