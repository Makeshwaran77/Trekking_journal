# Trekking Journal

A native iPhone trekking journal built with SwiftUI and MVVM.

## Requirements
- Xcode 16 or later
- iOS 17.0+
- iPhone (portrait only)

## Features
- Face ID authentication with a 4-digit local PIN fallback
- Dashboard with trek statistics and recent adventures
- Create, read, update and delete trek entries
- Search by trek name or location; filter by difficulty and year
- Difficulty insights, local persistence and form validation

## Architecture
Feature-oriented MVVM: Models, Views, ViewModels and Services are separated into focused files. Trek data is persisted locally using SwiftData.

## Setup
1. Open `TrekkingJournal.xcodeproj` in Xcode.
2. Select the `TrekkingJournal` scheme and an iPhone simulator.
3. Build and run.
4. On first launch, create a 4-digit PIN. Face ID is used when available and enrolled.

## Notes
The project is iPhone-only and portrait-only. Add a Face ID usage description is included in the app Info.plist settings.
