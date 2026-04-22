<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Company;
use Illuminate\Http\Request;

class CompanyController extends Controller
{
    /**
     * Validate a company/employer
     */
    public function validateCompany(Request $request)
    {
        $companyName = $request->query('companyName');
        
        $company = Company::where('name', $companyName)->first();

        if (!$company) {
            return response()->json([
                'Status' => false,
                'message' => 'Company not found'
            ], 404);
        }

        return response()->json([
            'Status' => true,
            'data' => $company
        ]);
    }

    /**
     * List all companies
     */
    public function index()
    {
        return response()->json([
            'data' => Company::all()->pluck('name')
        ]);
    }
}
