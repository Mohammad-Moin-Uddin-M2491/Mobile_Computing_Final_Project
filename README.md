# Expense Tracker for iOS

Expense Tracker is a Mobile Computing course project built with SwiftUI and Firebase. It gives users one place to record income and expenses, organize spending into custom categories, and see how daily spending and monthly totals change.

Running the app requires an Xcode project, supporting source files and assets, and a Firebase configuration. See [Build and run](#build-and-run).

## Features

| Area | Behavior in the checked-in source |
| --- | --- |
| Accounts | Register with email and password, record a name and mobile number with a country dialing code, select a display currency, sign in, request a password reset by email, and sign out. The Profile screen displays account details. |
| Quick Add | Create categories with searchable SF Symbols icons. Record income with an amount, date, and required note. Record expenses with a category, amount, payment type, and date, then confirm before saving. |
| Dashboard and history | See current-month income and expense totals, comparisons with the previous month, and up to three expense entries. The income list sorts records by date, newest first. |
| Spending charts | Switch between the current week and month, tap a daily bar to see its amount, and view income, expenses, savings, and each category’s share of spending for the selected period. |

## Screenshots

<p>
  <img src="https://github.com/user-attachments/assets/24f978bb-dfa3-4790-bace-a88f6bd16ce1" alt="Dashboard showing income, expenses, and a month-over-month comparison" width="225">
  <img src="https://github.com/user-attachments/assets/2f3fb9c5-df05-4237-a336-72a0a75989bb" alt="Weekly spending bars and an income, expense, and savings donut chart" width="225">
  <img src="https://github.com/user-attachments/assets/532638fc-f220-40d4-a88d-98fe19004d92" alt="Add Expense form with category, amount, payment type, and date fields" width="234">
</p>

More screens from the earlier build include [registration](https://github.com/user-attachments/assets/7d34c6b9-5495-4827-890a-75966a2969a5), [Quick Add](https://github.com/user-attachments/assets/98b2fa8d-4d5c-4377-9f48-452bc56dba78), [Collections](https://github.com/user-attachments/assets/fa522749-02ca-4998-b2f1-bf53e2adc30b), and a [simulator view of the weekly chart](https://github.com/user-attachments/assets/4012a5b0-d290-4f2b-b39c-a0de11f948f0). The screenshots illustrate the interface and show some screens whose supporting source is absent from this checkout.

## Architecture and calculations

The app uses SwiftUI for its screens, Combine’s `ObservableObject` and `@Published` for view state, SF Symbols for icons, and Apple’s Charts framework for the spending bars. The code is organized in an MVVM style. Some views, such as the income form, write to Firebase directly. The app delegate configures Firebase, and the app provides a shared `AuthViewModel` through the SwiftUI environment.

```mermaid
flowchart LR
    Account["Account screens"] --> AuthVM["AuthViewModel"]
    AuthVM --> Auth["Firebase Authentication"]
    AuthVM -->|Write and observe profile| DB["Cloud Firestore"]
    Forms["Quick Add forms"] -->|Write records| DB
    Views["Dashboard, history, and charts"] --> VM["Dashboard and chart view models"]
    VM -->|Load records for the user| Manager["FirestoreManager (source missing)"]
    Manager --> DB
```

- **Dashboard.** The income and expense cards sum each set of current-month records and compare their totals with the prior month. The view model requests those months by offset. The card labeled “AI Insight” uses fixed rules based on cash flow and savings rate, including a 20% savings threshold. It uses no model or AI service.
- **Charts.** The chart view model loads the signed-in user’s income and expense history, then filters it on the device using the current calendar. The weekly range runs Monday through Sunday. The monthly range runs from the first day of the month up to the first day of the next month. The app sums expenses by day, fills days without entries with zero, and groups expenses by category ID. Categories are ranked by spending and shown with their rounded percentage of period spending.
- **Savings and currency.** Chart savings are calculated as `max(income − expenses, 0)`. The screen passes income, expenses, and savings to the donut component, so the donut should be read as a summary of those three amounts. The profile’s currency determines the display symbol. Transaction documents store numeric amounts without a per-record currency or conversion rate.

### Firestore data model

The app writes to four top-level collections. Firebase Authentication supplies the user ID (UID). The profile document uses the UID as its document ID. Categories and transaction records carry a `userId` field. This table describes the fields written by the included code.

| Collection and document ID | Fields |
| --- | --- |
| `users/{uid}` | `uid`, `email`, `firstName`, `lastName`, `mobile`, `country`, `currency`, `createdAt`, `updatedAt`. The `country` map contains `isoCode`, `name`, `dialCode`, and `currencyName`. |
| `category/{uuid}` | `id`, `userId`, `name`, `iconName`, `createdAt`, `updatedAt`. The collection name is singular. |
| `expenses/{uuid}` | `id`, `userId`, `categoryId`, `categoryName`, `categoryIcon`, `amount`, `paymentType`, `date`, `createdAt`, `updatedAt`. Category labels and icons are copied into each expense when saved. |
| `incomes/{autoId}` | `userId`, `amount`, `date`, `note`, `createdAt`. Firestore generates the document ID. The Swift `Income` model expects a `uid` value, so the missing read layer needs to supply it when mapping this payload. |

The transaction date comes from the form and is written as a Firestore timestamp. Creation and update timestamps, where present, are assigned by Firestore.

## Repository structure

All 19 Swift files are in the repository root.

| Area | Files |
| --- | --- |
| App entry point | [Expense_TrackerApp.swift](Expense_TrackerApp.swift) |
| Accounts and profiles | [AuthViewModel.swift](AuthViewModel.swift), [LoginView.swift](LoginView.swift), [RegisterView.swift](RegisterView.swift), [ProfileView.swift](ProfileView.swift) |
| Dashboard and income history | [ExpenseHomeView.swift](ExpenseHomeView.swift), [ExpenseHomeViewModel.swift](ExpenseHomeViewModel.swift), [IncomesListView.swift](IncomesListView.swift) |
| Spending analysis | [ExpenseChartView.swift](ExpenseChartView.swift), [ChartViewModel.swift](ChartViewModel.swift) |
| Record entry and category management | [GeneralAddView.swift](GeneralAddView.swift), [AddCategorySheet.swift](AddCategorySheet.swift), [CategoriesViewModel.swift](CategoriesViewModel.swift), [AddExpenseView.swift](AddExpenseView.swift), [AddExpenseViewModel.swift](AddExpenseViewModel.swift), [AddIncomeSheet.swift](AddIncomeSheet.swift) |
| Record models | [Category.swift](Category.swift), [Expense.swift](Expense.swift), [Income.swift](Income.swift) |

## Build and run

The checkout is a source snapshot. It has no `.xcodeproj`, `.xcworkspace`, package manifest or lockfile, Firebase configuration, or Firestore rules. Cloning provides the source for review. A simulator build depends on recovering or implementing the missing app components listed below.

1. On macOS, clone the repository. Use an Xcode version supported by your chosen Firebase Apple SDK. The simulator screenshots show iOS 26.4. The original deployment target and SDK version are unspecified. [Firebase Apple setup and prerequisites](https://firebase.google.com/docs/ios/setup)

   ```sh
   git clone https://github.com/Mohammad-Moin-Uddin-M2491/Mobile_Computing_Final_Project.git
   cd Mobile_Computing_Final_Project
   ```

2. Open the complete project in Xcode if you have it. To reconstruct the target, create a SwiftUI iOS app, add the Swift files above to its app target, and use `Expense_TrackerApp` as the sole `@main` entry point. Supply the following missing definitions and resources.

   | Area | Required definitions or resources referenced by the source |
   | --- | --- |
   | App shell and account UI | `ContentView`, `CustomTabBar`, `RegisterViewModel`, `ForgotPasswordSheet`, `CountryData`, `RemoteFlagView`, `PasswordStrengthView`, and the login `logo` asset |
   | Record access and lists | `FirestoreManager`, `GroupCollectionsView`, `ExpensesListView`, `TransactionRowView`, `IncomeRowView`, `CategorySpending`, `SymbolCatalog`, `PaymentType`, and toast helpers |
   | Charts and formatting | `WeeklySpending`, `CategoryData`, `CategoryDonutGlowChart`, and shared currency, date, color, and trend helpers |

3. In Xcode, choose **File → Add Package Dependencies** and add `https://github.com/firebase/firebase-ios-sdk.git` using Swift Package Manager. Link the app target to `FirebaseAuth` and `FirebaseFirestore`, which bring in `FirebaseCore`. Follow the SDK guide for the selected version’s linker and app delegate settings. [Firebase Apple SDK installation](https://firebase.google.com/docs/ios/setup)
4. In the Firebase console, register an iOS app using the exact Xcode bundle identifier. Download `GoogleService-Info.plist` and add it to the app target so it is copied into the application bundle. Enable **Email/Password** in Authentication and create a Cloud Firestore database. [Firebase app registration and configuration](https://firebase.google.com/docs/ios/setup) · [Email/password authentication setup](https://firebase.google.com/docs/auth/ios/password-auth)
5. Configure Firestore rules for the data model above. Allow signed-in users to access only their own profile and records. Transaction and category queries should constrain `userId` to the signed-in UID to match ownership rules. [Firestore rules and ownership queries](https://firebase.google.com/docs/firestore/security/rules-query)
6. With the complete target and Firebase configuration in place, select an iPhone simulator and choose **Product → Run** (`⌘R`). If Firebase fails to initialize, check the plist name, bundle identifier, and target membership. For Firestore permission errors, check both ownership rules and the query filters.

## Verification and limitations

The checkout includes SwiftUI previews. It contains no automated test target, benchmark data, or formal evaluation results. Once the missing components are restored, the following manual checks can validate the main flows with a Firebase test project.

1. Register and sign in with a test account. Confirm that the profile loads, then check sign-out and the password reset email for that account.
2. Use **Quick Add** to create two categories. Add an income of 100 and two expenses of 30 and 10, one in each category, all dated today. Reopen the dashboard and charts. On a clean account, the selected period should show income of 100, expenses of 40, savings of 60, and category shares of 75% and 25%.
3. Switch between **This Week** and **This Month** and check that the recorded expenses appear on the correct day. Sign in with a second test account and verify that the first account’s records are inaccessible.

Known limitations in the supplied source:

- The dashboard’s **Total Balance** subtracts current-month expenses from the first returned income entry. It can differ from the net of all monthly income and expenses. The dashboard’s expense rows also display a fixed “Cash” label even though the form stores the selected payment type.
- Registration creates the Firebase Auth account before writing the Firestore profile. The registration screen checks the account flag after a fixed delay, so a success message can appear before the profile write has succeeded.
- The Collections screen and full expense list are referenced but absent. The dashboard view model delegates expense editing and deletion to an absent `FirestoreManager`, so the end-to-end behavior of those actions cannot be verified from this checkout.

Earlier roadmap ideas include category budgets, recurring transactions, CSV import and export, improved offline syncing, and shared household accounts.

## Contributors

| Contributor | Contributions recorded in Git |
| --- | --- |
| Mohammad Moin Uddin Moin | Firebase app bootstrap, account and profile data flow, login and registration screens, dashboard UI and view model, and project documentation. |
| Nure Alam Siddiki Prince (`PrinceSiddiki110`) | Transaction and category models, expense and income entry, category management, Quick Add, spending charts, income history, and the Profile screen. |

Several source file headers also credit Janarthanan Kannan, including those in the app entry point, authentication view model, and home dashboard.
