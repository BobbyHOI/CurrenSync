<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
*/

// Authentication / Identity
Route::post('/oauth/token', [AuthController::class, 'login']);
Route::post('/get-started', [AuthController::class, 'getStarted']);

// Reference Data (New)
Route::prefix('reference')->group(function () {
    Route::get('/banks', [Api\ReferenceDataController::class, 'banks']);
    Route::get('/loanpurposes', [Api\ReferenceDataController::class, 'loanPurposes']);
});

// Backward compatibility routes for legacy app
Route::get('/banks', [Api\ReferenceDataController::class, 'banks']);
Route::get('/loanpurposes', [Api\ReferenceDataController::class, 'loanPurposes']);
Route::get('/companies', [Api\ReferenceDataController::class, 'companies']);

// Company Validation (Public)
Route::get('/validate', [Api\CompanyController::class, 'validateCompany']);

// Protected Routes
Route::middleware('auth:sanctum')->group(function () {
    
    // User Profile
    Route::post('/admin/create-pin', [AuthController::class, 'createPin']);
    
    // Lending
    Route::get('/admin/cashrequests', [Api\LoanController::class, 'index']);
    Route::post('/admin/cashrequests', [Api\LoanController::class, 'store']);
    // Specific detail fetch
    Route::get('/admin/cashrequests/company/{companyId}/staff/{staffId}', [Api\LoanController::class, 'index']);
});
