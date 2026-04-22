<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->string('first_name');
            $table->string('last_name');
            $table->string('email')->unique();
            $table->string('password'); // Used for oauth login
            $table->string('staff_id')->unique();
            $table->string('bvn', 11)->nullable();
            $table->string('pin_hash')->nullable(); // For transaction/login verification
            $table->foreignId('company_id')->constrained();
            
            // Profile Info
            $table->string('telephone')->nullable();
            $table->string('address')->nullable();
            $table->string('job_title')->nullable();
            $table->string('picture_url')->nullable();
            
            // Next of Kin
            $table->string('kin_name')->nullable();
            $table->string('kin_phone')->nullable();
            $table->string('kin_address')->nullable();
            $table->string('kin_relationship')->nullable();

            // Additional Profile Data
            $table->date('bvn_dob')->nullable();
            $table->string('sex')->nullable();
            $table->string('marital_status')->nullable();
            $table->string('state_of_origin')->nullable();
            $table->string('lga_of_origin')->nullable();
            $table->date('employment_date')->nullable();

            $table->rememberToken();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('users');
    }
};
