# Trekking Journal

A native iPhone trekking journal built with SwiftUI, SwiftData and feature-focused MVVM.

## Requirements
- Xcode 16 or later
- iOS 17.0 or later
- iPhone only; portrait orientation

## Features
- First-launch 4-digit PIN setup with a salted SHA-256 digest stored in the device-only Keychain
- Face ID unlock when the device supports and has enrolled biometrics
- PIN fallback when Face ID is unavailable or authentication is cancelled
- Dashboard with total treks, distance, toughest grade, highest altitude and difficulty breakdown
- Create, view, edit and delete trek records
- Search by trek name or location
- Filter by difficulty and year
- Input validation and local SwiftData persistence
- Offline-safe mountain artwork built from SwiftUI gradients and SF Symbols

## Architecture
- **Models:** Trek and Difficulty
- **ViewModels:** DashboardViewModel, TrekListViewModel and TrekFormViewModel
- **Views:** SwiftUI screens and reusable components
- **Services:** AuthService for LocalAuthentication and Keychain access
- **Persistence:** SwiftData model container

## Run
1. Open `TrekkingJournal.xcodeproj` in Xcode on macOS.
2. Select the `TrekkingJournal` scheme.
3. Choose an iPhone simulator or connected iPhone.
4. Build and run.
5. On first launch, create and confirm a 4-digit PIN.

Face ID requires a compatible device with Face ID enrolled. The app uses the PIN if biometrics cannot be evaluated.

## Verification status
The repository source and project configuration have been reviewed and updated. A successful Xcode build and device test must still be completed on macOS; this cannot be truthfully marked as verified from the GitHub source editor alone.
