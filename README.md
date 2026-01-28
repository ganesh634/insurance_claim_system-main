# Insurance Claim Management System

A functional Flutter application for managing hospital insurance claims.

## Features

- **Claim Creation**: Easily create patient claims with policy details.
- **Financial Management**: 
  - Manage **Bills**: Add and edit medical bills.
  - Manage **Advances**: Track advance payments.
  - Manage **Settlements**: Log final or partial settlements.
- **Status Workflow**: Claims transition through states: 
  - `Draft` → `Submitted` → `Approved`/`Rejected` → `Partially Settled`.
- **Automatic Calculations**: Real-time updates of total bills, advances, settlements, and pending amounts.
- **Dashboard View**: Overview of all claims with status filtering and search.
- **Rich UI**: Modern Material 3 design with a clean, premium aesthetic.

## Tech Stack

- **Framework**: Flutter
- **State Management**: Provider
- **Design**: Material 3 + Google Fonts (Outfit)
- **Formatting**: Intl package for currency and dates
- **Architecture**: Clean model-provider-screen separation

## Getting Started

### Prerequisites

- Flutter SDK (latest stable recommended)
- Android Studio / VS Code with Flutter extension
- An emulator or physical device

### Running the App

1. Clone the repository (if applicable) or navigate to the project folder.
2. Run `flutter pub get` to install dependencies.
3. Run `flutter run` to launch the application.

## Business Logic

The app calculates the **Pending Amount** using the formula:
`Pending Amount = (Total Bill Amount) - (Total Advances + Total Settlements)`

Status transitions are logically restricted:
- Only `Draft` claims can be `Submitted`.
- Only `Submitted` claims can be `Approved` or `Rejected`.
- Only `Approved` or `Partially Settled` claims can receive `Settlements`.

## Screenshots / Walkthrough

The application is structured as follows:
- **Dashboard**: Lists all claims with status chips and pending amounts.
- **Detail View**: Tabbed interface for Bills, Advances, and Settlements.
- **Actions**: Context-aware buttons for state transitions (Submit, Approve, Settle).

---

Developed for the Insurance Claim Management assignment.
