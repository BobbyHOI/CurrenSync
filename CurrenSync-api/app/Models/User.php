<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'first_name',
        'last_name',
        'email',
        'password',
        'staff_id',
        'bvn',
        'pin_hash',
        'company_id',
        'telephone',
        'address',
        'job_title',
        'picture_url',
        'kin_name',
        'kin_phone',
        'kin_address',
        'kin_relationship',
        'bvn_dob',
        'sex',
        'marital_status',
        'state_of_origin',
        'lga_of_origin',
        'employment_date'
    ];

    protected $hidden = [
        'password',
        'remember_token',
        'pin_hash'
    ];

    public function company()
    {
        return $this->belongsTo(Company::class);
    }

    public function loanRequests()
    {
        return $this->hasMany(LoanRequest::class);
    }
}
