<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Company extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'interest_rate',
        'minimum_loan_tenor',
        'maximum_loan_tenor',
        'minimum_loan_amount',
        'maximum_loan_amount',
        'is_registered'
    ];

    public function users()
    {
        return $this->hasMany(User::class);
    }
}
