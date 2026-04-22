<p align="center">
  <img src="CurrenSync/Assets.xcassets/CurrenSync Assets/CurrenSync logo.imageset/CurrenSync logo.png" width="200" alt="CurrenSync Logo">
</p>

<p align="center">
  <img src="CurrenSync/Assets.xcassets/CurrenSync Assets/cs_long.png" width="400" alt="CurrenSync Branding">
</p>

---

# CurrenSync

CurrenSync is a high-performance financial management ecosystem designed to streamline lending and credit operations. By integrating intelligent valuation logic with a secure, user-centric mobile experience, CurrenSync bridges the gap between employers and financial services.

## ✨ Core Features

- **Intelligent Valuation**: Automated calculation of loan limits and interest rates based on employer-verified data and financial profiles.
- **One-Click Lending**: Seamless loan application process designed for speed and efficiency.
- **Comprehensive Loan Management**: Real-time tracking of loan history, application status, and repayment schedules.
- **Employer Integration**: Secure company selection and validation to ensure accurate credit assessment.
- **Advanced Security**: Multi-layered protection including secure PIN creation, token-based authentication, and hashed data storage.
- **Interactive Dashboard**: A dynamic home screen providing instant access to financial health, pending requests, and account settings.
- **Profile Customization**: Full control over user identity with secure profile updates and image management.

## 🛠️ Technology Stack

- **Mobile**: iOS (Swift, UIKit)
- **Backend**: PHP (Laravel/API focused architecture)
- **Storage**: SQL-based financial database
- **Security**: SHA-256 Hashing, Token-based Auth

## 🚀 Getting Started

1. **Clone the repository**: `git clone <repo-url>`
2. **iOS App Setup**: 
   - Open `CurrenSync.xcodeproj` in Xcode.
   - Copy `CurrenSync/Config.swift.example` to `CurrenSync/Config.swift`.
   - Fill in your API and Intercom keys in `Config.swift`.
   - Run on a simulator or device.
3. **API Setup**: 
   - Navigate to `CurrenSync-api`.
   - Run `composer install` and `php artisan key:generate`.
   - Configure your `.env` file with your database credentials.
   - Run `php artisan migrate --seed` to setup the database and test accounts.
   - Start the server: `php artisan serve`.

