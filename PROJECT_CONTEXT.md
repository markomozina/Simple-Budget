# SimpleBudget - Project Context and Current State

## 1) Project Summary

`SimpleBudget` is a SwiftUI + SwiftData iOS budgeting app focused on fast transaction entry and clean day/month overviews.

The app has been intentionally shaped around:

- Minimal interface
- Fast add/edit flow
- Day-first navigation for spending review
- Month drilldown with summary + filter controls

The app currently supports creating, viewing, editing, deleting, filtering, and summarizing transactions.

---

## 2) Tech Stack

- Language: Swift
- UI: SwiftUI
- Persistence: SwiftData (`@Model`, `@Query`, `modelContainer`)
- Target style: modern, minimal, iOS-native components

No backend is used. Data is stored locally on device using SwiftData.

---

## 3) Data Model

### `TransactionCategory`
File: `SimpleBudget/TransactionCategory.swift`

Enum with raw values containing emoji + label:

- `🛒 Groceries`
- `🍽️ Dining & Coffee`
- `🚗 Transport`
- `🏠 Bills & Housing`
- `🛍️ Shopping`
- `🍿 Entertainment`
- `🏥 Health`
- `💵 Income`

Conformances:

- `String`
- `Codable`
- `CaseIterable`

Additional metadata:

- `tintColor: Color` used for category pill styling in transaction rows.

### `Transaction`
File: `SimpleBudget/Transaction.swift`

SwiftData model:

- `title: String`
- `amount: Double`
- `date: Date` (defaults to `Date()`)
- `category: TransactionCategory`

---

## 4) App Configuration

File: `SimpleBudget/SimpleBudgetApp.swift`

The app uses:

```swift
.modelContainer(for: Transaction.self)
```

This configures SwiftData local persistence for `Transaction`.

The original Xcode template model (`Item`) was removed.

---

## 5) Main Screens and Navigation

## Home (`ContentView`)
File: `SimpleBudget/ContentView.swift`

Primary behaviors:

- Shows transactions grouped by day (not individual transactions at root)
- Displays day rows with date + total for that day
- Floating add button opens add sheet
- Segmented filter:
  - `All`
  - `Expenses`
  - `Income`
- Home summary card:
  - Total spent
  - Income
  - Net

Empty-state behavior:

- If there are no transactions at all: `No days yet`
- If filter has no results: `No matching transactions` (filter remains visible so user is not stuck)

Toolbar:

- `Months` button opens monthly overview.

## Month Overview (`MonthOverviewView`)
Defined in: `SimpleBudget/ContentView.swift`

- Lists months derived from current (filtered) transaction set
- Each month row shows month name + total
- Tap month -> opens month detail (`MonthDaysView`)

## Month Detail (`MonthDaysView`)
Defined in: `SimpleBudget/ContentView.swift`

- Segmented filter identical to home (`All / Expenses / Income`) but scoped to selected month
- Summary card for selected month:
  - Total spent
  - Income
  - Net
- Day list for that month with day totals
- Tap day -> opens day detail (`DayTransactionsView`)

## Day Detail (`DayTransactionsView`)
Defined in: `SimpleBudget/ContentView.swift`

- Summary card for selected day:
  - Total spent
  - Income
  - Net
- Transaction list for that day
- Transaction row includes:
  - Title
  - Amount
  - Category pill with category tint color
  - Time
- Tap transaction -> edit sheet
- Swipe action (trailing) -> delete transaction

---

## 6) Transaction Input and Editing

## Add Transaction Sheet (`AddTransactionView`)
File: `SimpleBudget/AddTransactionView.swift`

Inputs:

- Large amount `TextField` (`.decimalPad`)
- Title `TextField`
- Category `Picker`
- Date `DatePicker` (`.compact`)

Validation:

- Save disabled when:
  - amount cannot be parsed as number
  - trimmed title is empty
- Inline validation messages shown for invalid amount / whitespace-only title

Save action:

- Inserts `Transaction` into `modelContext`
- Auto-dismisses sheet

## Edit Transaction Sheet (`EditTransactionView`)
File: `EditTransactionView.swift`

Behavior mirrors Add flow, but with prefilled values from selected transaction.

Save action updates existing transaction fields and saves context.

---

## 7) Shared UI Building Blocks

## `SummaryCardView`
Defined in: `SimpleBudget/ContentView.swift`

Reusable summary component used in:

- Home overview
- Month detail overview
- Day detail overview

Displays:

- Total spent
- Income
- Net (green if positive, red if negative)

Design:

- Rounded card
- Thin material background
- Subtle border
- Internal row separators

---

## 8) Preview and Development Support

## `PreviewData`
File: `PreviewData.swift`

Contains a seeded in-memory `ModelContainer` for previews.

Purpose:

- Better preview realism
- Deterministic sample transactions across screens

---

## 9) Design Direction Implemented

The current UI follows a minimal and practical style:

- Clear hierarchy via grouped sections (`Filter`, `Overview`, `Days`, `Summary`, `Expenses`)
- Floating add button for quick capture
- Emoji categories preserved for immediate recognition
- Additional category tinting for faster scanning
- Compact and native iOS controls

---

## 10) Key Behavior Decisions

- Root screen is day-based, not transaction-based.
- Day entries are derived from transactions (no separate Day model).
- Deleting the last transaction for a day removes that day from lists naturally.
- Edit opens as sheet from day transaction row tap.
- Deletion uses row swipe actions to avoid conflicts with back navigation gestures.

---

## 11) Current Limitations / Known Gaps

- Amount parsing currently uses a simple string-to-`Double` conversion strategy with comma replacement in add/edit views.
  - Works for common cases but not fully locale-robust.
- No charts/analytics beyond card summaries.
- No cloud sync/multi-device support.
- No explicit export/import feature.
- No authentication/user profiles.

---

## 12) Files of Interest

- `SimpleBudget/SimpleBudgetApp.swift` - app entry + model container
- `SimpleBudget/Transaction.swift` - SwiftData model
- `SimpleBudget/TransactionCategory.swift` - category enum + tint mapping
- `SimpleBudget/ContentView.swift` - main navigation + day/month dashboards + summaries
- `SimpleBudget/AddTransactionView.swift` - add flow
- `EditTransactionView.swift` - edit flow
- `PreviewData.swift` - seeded preview container

---

## 13) Git and Repository Hygiene Changes

Completed cleanup:

- Removed template `Item.swift`
- Added `.gitignore` for:
  - `.DS_Store`
  - Xcode user data (`xcuserdata`)
  - `DerivedData/`
  - `Products/`
- Removed tracked `xcuserdata` from repository

This keeps the repo cleaner and safer for public sharing.

---

## 14) Suggested Next Steps (Optional)

Potential next improvements:

- Locale-aware amount parsing/formatting utility shared across add/edit and display
- Lightweight tests for:
  - Transaction creation/editing
  - Filter/grouping logic
  - Summary totals
- Monthly charts (bar/line) for trend visibility
- Export (CSV / JSON)

