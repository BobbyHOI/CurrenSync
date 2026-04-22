<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Company;
use Illuminate\Http\Request;

class ReferenceDataController extends Controller
{
    /**
     * Get list of banks
     */
    public function banks()
    {
        // In a real app, this might come from a DB table or a payment gateway API like Paystack/Flutterwave
        $banks = [
            ['id' => 1, 'name' => 'Access Bank'],
            ['id' => 2, 'name' => 'First Bank of Nigeria'],
            ['id' => 3, 'name' => 'Guaranty Trust Bank'],
            ['id' => 4, 'name' => 'Zenith Bank'],
            ['id' => 5, 'name' => 'United Bank for Africa'],
        ];

        return response()->json(['data' => $banks]);
    }

    /**
     * Get loan purposes
     */
    public function loanPurposes()
    {
        $purposes = [
            "Medical Emergency",
            "School Fees",
            "Rent",
            "Business Expansion",
            "Asset Acquisition",
            "Travel",
            "Others"
        ];

        return response()->json(['data' => $purposes]);
    }

    /**
     * Get all companies
     */
    public function companies()
    {
        return response()->json([
            'data' => Company::where('is_registered', true)->get(['id', 'name'])
        ]);
    }
}
