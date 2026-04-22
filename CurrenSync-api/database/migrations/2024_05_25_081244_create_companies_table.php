<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('companies', function (Blueprint $table) {
            $table->id();
            $table->string('name')->unique();
            $table->decimal('interest_rate', 5, 2)->default(0.00);
            $table->integer('minimum_loan_tenor')->default(1);
            $table->integer('maximum_loan_tenor')->default(12);
            $table->integer('minimum_loan_amount')->default(1000);
            $table->integer('maximum_loan_amount')->default(500000);
            $table->boolean('is_registered')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('companies');
    }
};
