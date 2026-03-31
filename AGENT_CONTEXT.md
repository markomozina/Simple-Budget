# AGENT_CONTEXT - SimpleBudget

## Purpose
Fast onboarding context for coding agents working on this repo.

## Stack
- Swift
- SwiftUI
- SwiftData (local persistence)

## Core Model
- `Transaction` (`SimpleBudget/Transaction.swift`)
  - `title: String`
  - `amount: Double`
  - `date: Date`
  - `category: TransactionCategory`
- `TransactionCategory` (`SimpleBudget/TransactionCategory.swift`)
  - Enum with emoji labels and `tintColor`.

## App Entry
- `SimpleBudget/SimpleBudgetApp.swift`
- Uses `.modelContainer(for: Transaction.self)`

## Main UI Architecture
- `SimpleBudget/ContentView.swift`
  - Home screen shows days (grouped from transactions), not raw transaction list.
  - Floating add button opens `AddTransactionView` sheet.
  - Home has segmented filter: `All / Expenses / Income`.
  - Home has summary card: spent, income, net.
  - Toolbar has `Months` navigation.

### Month Flow
- `MonthOverviewView` (in `ContentView.swift`):
  - Lists months with totals.
- `MonthDaysView` (in `ContentView.swift`):
  - Month-specific segmented filter (`All / Expenses / Income`)
  - Month summary card
  - Day list for selected month

### Day Flow
- `DayTransactionsView` (in `ContentView.swift`):
  - Day summary card
  - Transaction rows with category pill tint
  - Tap row -> `EditTransactionView` sheet
  - Trailing swipe action -> delete

## Input Views
- `SimpleBudget/AddTransactionView.swift`
  - amount/title/category/date inputs
  - inline validation for invalid amount / whitespace title
  - save inserts transaction and dismisses
- `EditTransactionView.swift`
  - prefilled edit flow
  - same validation behavior
  - save updates existing transaction

## Preview Support
- `PreviewData.swift` provides seeded in-memory model container.

## Design/Behavior Decisions
- Day and month entities are derived from transactions (no separate stored Day/Month model).
- Deleting last transaction of a day removes that day from lists naturally.
- Filter empty states must keep filter controls visible (avoid “stuck” states).

## Known Gaps
- Amount parsing is not fully locale-robust yet (simple parsing in add/edit).
- No cloud sync, export/import, auth, or analytics charts yet.

## Repo Hygiene
- `.gitignore` excludes `xcuserdata`, build artifacts, and macOS metadata.
- `SimpleBudget.xcodeproj/xcuserdata` removed from tracking.

## Agent Guardrails
- Keep existing navigation pattern: Home -> Month -> Day -> Edit.
- Prefer small iterative changes and verify with Xcode diagnostics/build.
- Avoid reintroducing template `Item` model or old SwiftData template patterns.

