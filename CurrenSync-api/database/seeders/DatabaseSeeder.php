<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\Company;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // 1. Create a Test Company
        $company = Company::create([
            'name' => 'CurrenSync Corp',
            'interest_rate' => 5.00,
            'minimum_loan_tenor' => 1,
            'maximum_loan_tenor' => 12,
            'minimum_loan_amount' => 1000,
            'maximum_loan_amount' => 1000000,
            'is_registered' => true
        ]);

        // 2. Create the Service Account User (root@email.com)
        // This is the account used by the app's loading screen
        User::create([
            'first_name' => 'System',
            'last_name' => 'Root',
            'email' => 'root@email.com',
            'password' => Hash::make('password123'), // Replace with your tokenPassword
            'staff_id' => 'ROOT-001',
            'company_id' => $company->id,
            'job_title' => 'System Administrator'
        ]);

        // 3. Create a Test User for the App
        User::create([
            'first_name' => 'John',
            'last_name' => 'Doe',
            'email' => 'john.doe@example.com',
            'password' => Hash::make('password123'),
            'staff_id' => 'CS-101',
            'company_id' => $company->id,
            'telephone' => '08012345678',
            'address' => '123 CurrenSync Street, Lagos',
            'job_title' => 'Software Engineer',
            'sex' => 'Male',
            'marital_status' => 'Single',
            'state_of_origin' => 'Lagos',
            'lga_of_origin' => 'Ikeja',
            'employment_date' => '2022-01-15'
        ]);
    }
}
