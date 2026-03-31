# SimpleBudget

SimpleBudget is a minimal iOS budgeting app built with SwiftUI and SwiftData.

It helps you quickly capture transactions, review spending by day, and drill down by month.

## Features

- Fast transaction entry with add sheet
- Edit existing transactions
- Delete transactions from day view (swipe action)
- Day-based home dashboard
- Month overview and month drilldown
- Summary cards with:
  - Total spent
  - Income
  - Net
- Filters:
  - All
  - Expenses only
  - Income only
- Local on-device persistence using SwiftData

## App Structure

- Home: grouped by day, with overall summary and filter
- Months: month list with totals
- Month detail: month summary + day list + month filter
- Day detail: day summary + transaction list with edit/delete

## Requirements

- Xcode 15+ (recommended)
- iOS simulator or physical iPhone
- macOS with Swift toolchain from Xcode

## Run the App

1. Open `SimpleBudget.xcodeproj` in Xcode.
2. Select an iPhone simulator.
3. Press `Cmd + R` to build and run.

## Notes for Simulator Keyboard

If keyboard input does not appear in simulator:

1. In Simulator menu: `I/O > Keyboard`
2. Ensure `Toggle Software Keyboard` is enabled
3. If needed, disable `Connect Hardware Keyboard`

## Data Model

### Transaction
- title
- amount
- date
- category

### Categories
- 🛒 Groceries
- 🍽️ Dining & Coffee
- 🚗 Transport
- 🏠 Bills & Housing
- 🛍️ Shopping
- 🍿 Entertainment
- 🏥 Health
- 💵 Income

## Persistence

The app uses:

```swift
.modelContainer(for: Transaction.self)
```

Data is stored locally on device via SwiftData.

## Repository

This repository excludes local Xcode user metadata and build artifacts via `.gitignore`.

