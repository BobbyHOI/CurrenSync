<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Company;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class AuthController extends Controller
{
    /**
     * Handle OAuth token request (Login)
     */
    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'username' => 'required',
            'password' => 'required',
            'client_id' => 'required',
            'client_secret' => 'required',
        ]);

        if ($validator->fails()) {
            return response()->json(['error' => 'invalid_request'], 400);
        }

        // Verify App Identity (Mocking Passport behavior in Sanctum)
        $validClientId = env('CURRENSYNC_CLIENT_ID', '6');
        $validClientSecret = env('CURRENSYNC_CLIENT_SECRET', 'VHMi3OlUnNVzklfRqEbO2k8WPHFB0TP5sCczK1VE');

        if ($request->client_id !== $validClientId || $request->client_secret !== $validClientSecret) {
            return response()->json(['error' => 'unauthorized_client'], 401);
        }

        $user = User::where('email', $request->username)
                    ->orWhere('staff_id', $request->username)
                    ->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json(['error' => 'invalid_grant'], 401);
        }

        $token = $user->createToken('CurrenSyncApp')->plainTextToken;

        return response()->json([
            'access_token' => $token,
            'token_type' => 'Bearer',
            'expires_in' => 3600 // Example
        ]);
    }

    /**
     * Set User PIN
     */
    public function createPin(Request $request)
    {
        $user = $request->user();
        
        $validator = Validator::make($request->all(), [
            'pin' => 'required|numeric|digits:4',
        ]);

        if ($validator->fails()) {
            return response()->json(['error' => 'Invalid PIN format'], 400);
        }

        $user->update([
            'pin_hash' => Hash::make($request->pin)
        ]);

        return response()->json(['status' => 'success', 'message' => 'PIN created successfully']);
    }

    /**
     * Get Started (Initial User Data Fetch/Registration)
     * Matches Swift: \(endPoint)/get-started?staffId=...&lastName=...&companyName=...
     */
    public function getStarted(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'staffId' => 'required',
            'lastName' => 'required',
            'companyName' => 'required',
        ]);

        if ($validator->fails()) {
            return response()->json(['error' => 'Validation error'], 400);
        }

        $company = Company::where('name', $request->companyName)->first();
        if (!$company) {
            return response()->json(['error' => 'Company not found'], 404);
        }

        $user = User::where('staff_id', $request->staffId)
                    ->where('last_name', $request->lastName)
                    ->where('company_id', $company->id)
                    ->first();

        if (!$user) {
            return response()->json(['error' => 'User not registered with this company'], 404);
        }

        return response()->json([
            'data' => [
                'full_name' => $user->first_name . ' ' . $user->last_name,
                'first_name' => $user->first_name,
                'last_name' => $user->last_name,
                'oracle_no' => $user->staff_id,
                'address_line1' => $user->address,
                'current_job_title' => $user->job_title,
                'bvn_dob' => $user->bvn_dob,
                'telephone' => $user->telephone,
                'email' => $user->email,
                'kin_name' => $user->kin_name,
                'kin_phone' => $user->kin_phone,
                'kin_address' => $user->kin_address,
                'kin_relationship' => $user->kin_relationship,
                'sex' => $user->sex,
                'marital_status' => $user->marital_status,
                'state_of_origin' => $user->state_of_origin,
                'lga_of_origin' => $user->lga_of_origin,
                'start_date' => $user->employment_date,
                'picture_url' => $user->picture_url,
                'pin' => $user->pin_hash ? 1 : 0, // Using 1/0 to indicate presence as per legacy app
                'company' => [
                    'data' => $company
                ]
            ]
        ]);
    }
}
