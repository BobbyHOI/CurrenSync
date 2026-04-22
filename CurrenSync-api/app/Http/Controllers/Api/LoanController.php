<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\LoanRequest;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class LoanController extends Controller
{
    /**
     * Get Loan History for User
     */
    public function index(Request $request, $companyId = null, $staffId = null)
    {
        $user = $request->user();
        
        // If staffId/companyId provided in path (legacy support), verify it matches
        if ($staffId && $user->staff_id != $staffId) {
            return response()->json(['error' => 'Unauthorized'], 403);
        }

        $loans = $user->loanRequests()->orderBy('request_date', 'desc')->get();
        
        // Transform for iOS App
        $transformed = $loans->map(function ($loan) use ($user) {
            $interestRate = $user->company->interest_rate / 100;
            $totalRepayment = $loan->amount * (1 + $interestRate);
            $monthlyRepayment = $totalRepayment / $loan->tenor;

            // Map Status to iOS Numeric Codes
            $statusMap = [
                'pending' => "5",
                'approved' => "2",
                'disbursed' => "1",
                'declined' => "0",
                'repaid' => "3"
            ];

            return [
                'id' => $loan->id,
                'loan_purpose' => $loan->purpose,
                'approval_status' => $statusMap[$loan->status] ?? "5",
                'amount' => number_format($loan->amount, 2, '.', ''),
                'loan_start_month' => $loan->request_date->format('d/m/Y'),
                'loan_end_month' => $loan->request_date->addMonths($loan->tenor)->format('d/m/Y'),
                'monthly_repayment' => number_format($monthlyRepayment, 2, '.', ''),
                'total_repayment' => number_format($totalRepayment, 2, '.', ''),
                'request_date' => $loan->request_date->toIso8601String()
            ];
        });
        
        return response()->json([
            'data' => $transformed
        ]);
    }

    /**
     * Submit a new Loan Request
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'amount' => 'required|numeric',
            'tenor' => 'required|integer',
            'purpose' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['error' => 'Validation failed'], 400);
        }

        $loan = LoanRequest::create([
            'user_id' => $request->user()->id,
            'amount' => $request->amount,
            'tenor' => $request->tenor,
            'purpose' => $request->purpose,
            'status' => 'pending',
            'request_date' => now()
        ]);

        return response()->json([
            'status' => 'success',
            'data' => $loan
        ], 201);
    }
}
