<img width="735" height="1600" alt="WhatsApp Image 2026-04-21 at 20 14 11" src="https://github.com/user-attachments/assets/2f3fb9c5-df05-4237-a336-72a0a75989bb" />
<img width="735" height="1600" alt="WhatsApp Image 2026-04-21 at 20 14 11" src="https://github.com/user-attachments/assets/24f978bb-dfa3-4790-bace-a88f6bd16ce1" />
<img width="555" height="1058" alt="Screenshot 2026-04-20 at 11 41 39ΓÇ»PM" src="https://github.com/user-attachments/assets/532638fc-f220-40d4-a88d-98fe19004d92" />
<img width="555" height="1058" alt="Screenshot 2026-04-20 at 11 41 25ΓÇ»PM" src="https://github.com/user-attachments/assets/98b2fa8d-4d5c-4377-9f48-452bc56dba78" />
<img width="555" height="1058" alt="Screenshot 2026-04-20 at 11 41 21ΓÇ»PM" src="https://github.com/user-attachments/assets/fa522749-02ca-4998-b2f1-bf53e2adc30b" />
<img width="555" height="1058" alt="Screenshot 2026-04-20 at 11 41 17ΓÇ»PM" src="https://github.com/user-attachments/assets/157937c0-6753-4048-884a-b8f1aaf2367e" />
<img width="555" height="1058" alt="Screenshot 2026-04-20 at 11 42 09ΓÇ»PM" src="https://github.com/user-attachments/assets/7d34c6b9-5495-4827-890a-75966a2969a5" />
<img width="555" height="1058" alt="Screenshot 2026-04-20 at 11 41 13ΓÇ»PM" src="https://github.com/user-attachments/assets/4012a5b0-d290-4f2b-b39c-a0de11f948f0" />
# Expense Tracker (SwiftUI + Firebase)

An iOS expense tracking application built with SwiftUI and Firebase.
It helps users manage income and expenses, track category-wise spending, compare month-over-month trends, and visualize financial activity with interactive charts.

![Expense Tracker Banner](screens/expense_tracker_banner.png)

## Table of Contents

1. [Project Overview](#project-overview)
2. [Key Features](#key-features)
3. [Tech Stack](#tech-stack)
4. [Architecture](#architecture)
5. [Folder Structure](#folder-structure)
6. [Firestore Data Model](#firestore-data-model)
7. [Getting Started](#getting-started)
8. [How to Run](#how-to-run)
9. [Testing](#testing)
10. [Troubleshooting](#troubleshooting)
11. [Roadmap Ideas](#roadmap-ideas)
12. [Contributing](#contributing)

## Project Overview

Expense Tracker is a personal finance app for iOS where users can:

- Register and log in with Firebase Authentication
- Set profile details (name, mobile, country, currency)
- Create custom spending categories with SF Symbols icons
- Add income and expense records
- View grouped transaction lists
- Analyze spending through weekly/monthly charts and category summaries

The app currently uses a dark-themed SwiftUI interface and Firebase Firestore as the backend data store.

## Key Features

### Authentication and Profile

- Email/password sign up and sign in
- Password reset via email
- Profile data stored in Firestore (`users/{uid}`)
- Country-aware mobile and currency selection

### Expense and Income Management

- Add expenses with:
	- Category
	- Amount
	- Payment type (cash/card/bank, etc.)
	- Date
- Add income with amount, note, and date
- Manage categories with icon search and custom selection

### Dashboard and Collections

- Home screen with:
	- Total balance
	- Current month income and expense
	- Month-over-month trend percentages
	- Recent income/expense previews
- Collections tab with category grid and quick previews
- Full list screens for incomes and expenses
- Expense edit and delete actions with confirmation

### Analytics

- Weekly and monthly spending bar charts
- Income vs Expense vs Savings donut visualization
- Category summary with percentages
- Currency-aware formatting across screens

## Tech Stack

- Language: Swift 6
- UI: SwiftUI
- Charts: Apple Charts framework
- Backend: Firebase
	- Firebase Auth
	- Cloud Firestore
- Dependency Management: Swift Package Manager (via Xcode)

## Architecture

This project follows a practical MVVM style:

- `Views`: SwiftUI screens and components
- `ViewModels`: state management, validation, business logic, Firestore calls orchestration
- `Models`: app data entities (`Income`, `Expenses`, `Category`, etc.)
- `Helpers`: utility functions, shared UI helpers, formatting, chart helpers, and logging

### Main flow

1. `Expense_TrackerApp` initializes Firebase.
2. `AuthViewModel` is injected as a shared environment object.
3. `ContentView` opens login flow.
4. After authentication, user lands on `ExpenseHomeView` with tab-based navigation.

## Folder Structure

```text
Expense-Tracker-Full/
├── README.md
├── Expense Tracker/
│   ├── Expense_TrackerApp.swift
│   ├── Helpers/
│   ├── Models/
│   ├── ViewModels/
│   └── Views/
├── Expense Tracker.xcodeproj/
└── screens/
```

## Firestore Data Model

The app uses top-level Firestore collections with a `userId` field for ownership.

### 1) `users` collection

Document ID: `uid` from Firebase Auth

Example fields:

```json
{
	"uid": "<firebase_uid>",
	"email": "user@example.com",
	"firstName": "John",
	"lastName": "Doe",
	"mobile": "1234567890",
	"country": {
		"isoCode": "US",
		"name": "United States",
		"dialCode": "1",
		"currencyName": "USD - US Dollar"
	},
	"currency": "USD - US Dollar",
	"createdAt": "serverTimestamp",
	"updatedAt": "serverTimestamp"
}
```

### 2) `category` collection

```json
{
	"id": "<uuid>",
	"userId": "<firebase_uid>",
	"name": "Food",
	"iconName": "fork.knife",
	"createdAt": "serverTimestamp",
	"updatedAt": "serverTimestamp"
}
```

### 3) `expenses` collection

```json
{
	"id": "<uuid>",
	"userId": "<firebase_uid>",
	"categoryId": "<uuid>",
	"categoryName": "Food",
	"categoryIcon": "fork.knife",
	"amount": 45.5,
	"paymentType": "Cash",
	"date": "timestamp",
	"createdAt": "serverTimestamp",
	"updatedAt": "serverTimestamp"
}
```

### 4) `incomes` collection

```json
{
	"userId": "<firebase_uid>",
	"amount": 1200,
	"date": "timestamp",
	"note": "Salary",
	"createdAt": "serverTimestamp"
}
```

## Getting Started

### Prerequisites

- macOS with latest stable Xcode
- iOS Simulator or a physical iPhone
- Firebase project with:
	- Authentication (Email/Password)
	- Firestore Database

### Firebase setup

1. Create a Firebase project in Firebase Console.
2. Add an iOS app with your bundle identifier.
3. Download `GoogleService-Info.plist`.
4. Place the plist file in the app target root (`Expense Tracker/`) and ensure target membership is enabled.
5. In Firebase Console, enable Email/Password sign-in method.
6. Create Firestore database in production or test mode.

## How to Run

1. Open `Expense Tracker.xcodeproj` in Xcode.
2. Let Xcode resolve Swift Package Manager dependencies.
3. Select an iOS simulator.
4. Build and run (`Cmd + R`).

## Testing

The project includes tests for stats helper behavior (percent changes, formatting, and trend colors).

- Test file: `Expense Tracker/Helpers/StatsHelpersTests.swift`

Run tests from Xcode:

1. Open Product menu.
2. Select Test (`Cmd + U`).

## Troubleshooting

### Firebase not initialized

- Ensure `GoogleService-Info.plist` exists and is included in the app target.
- Confirm `FirebaseApp.configure()` is called at launch.

### Firestore permission errors

- Verify Firestore rules allow authenticated read/write for expected collections.
- Confirm the app writes `userId` correctly for incomes, expenses, and categories.

### Empty charts or dashboard data

- Add some income and expense records first.
- Ensure record `date` fields are valid Firestore timestamps.

### Build issues after dependency updates

- Clean build folder in Xcode.
- Reset package caches if needed and resolve packages again.

## Roadmap Ideas

- Budget limits by category
- Recurring transactions
- CSV export/import
- Better offline support and syncing
- Multi-account or shared household mode

## Contributing

Contributions are welcome.

1. Fork the repository
2. Create a feature branch
3. Commit your changes with clear messages
4. Open a pull request

Please keep code style consistent with the existing SwiftUI + MVVM structure.
