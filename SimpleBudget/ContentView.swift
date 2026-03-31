//
//  ContentView.swift
//  SimpleBudget
//
//  Created by Marko Mozina on 30. 3. 2026.
//

import SwiftUI
import SwiftData

private enum TransactionFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case expenses = "Expenses"
    case income = "Income"

    var id: String { rawValue }
}

struct ContentView: View {
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @State private var isShowingAddSheet = false
    @State private var selectedFilter: TransactionFilter = .all

    private var currencyCode: String {
        Locale.current.currency?.identifier ?? "USD"
    }

    private var filteredTransactions: [Transaction] {
        switch selectedFilter {
        case .all:
            return transactions
        case .expenses:
            return transactions.filter { $0.category != .income }
        case .income:
            return transactions.filter { $0.category == .income }
        }
    }

    private var groupedByDay: [Date: [Transaction]] {
        Dictionary(grouping: filteredTransactions) { transaction in
            Calendar.current.startOfDay(for: transaction.date)
        }
    }

    private var sortedDays: [Date] {
        groupedByDay.keys.sorted(by: >)
    }

    private var incomeTotal: Double {
        filteredTransactions
            .filter { $0.category == .income }
            .reduce(0.0) { $0 + $1.amount }
    }

    private var expenseTotal: Double {
        filteredTransactions
            .filter { $0.category != .income }
            .reduce(0.0) { $0 + $1.amount }
    }

    private var netTotal: Double {
        incomeTotal - expenseTotal
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                if transactions.isEmpty {
                    ContentUnavailableView(
                        "No days yet",
                        systemImage: "calendar.badge.plus",
                        description: Text("Tap + to add your first transaction.")
                    )
                    .padding(.bottom, 70)
                } else {
                    List {
                        Section("Filter") {
                            Picker("Filter", selection: $selectedFilter) {
                                ForEach(TransactionFilter.allCases) { filter in
                                    Text(filter.rawValue).tag(filter)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        if filteredTransactions.isEmpty {
                            Section {
                                ContentUnavailableView(
                                    "No matching transactions",
                                    systemImage: "line.3.horizontal.decrease.circle",
                                    description: Text("Try a different filter.")
                                )
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                            }
                        } else {
                            Section("Overview") {
                                SummaryCardView(
                                    expenseTotal: expenseTotal,
                                    incomeTotal: incomeTotal,
                                    netTotal: netTotal,
                                    currencyCode: currencyCode
                                )
                                .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                                .listRowBackground(Color.clear)
                            }

                            Section("Days") {
                                ForEach(sortedDays, id: \.self) { day in
                                    NavigationLink {
                                        DayTransactionsView(
                                            day: day,
                                            transactions: groupedByDay[day] ?? [],
                                            currencyCode: currencyCode
                                        )
                                    } label: {
                                        HStack {
                                            Text(day, format: .dateTime.weekday(.abbreviated).day().month().year())
                                                .font(.headline)
                                            Spacer()
                                            let dayTotal = (groupedByDay[day] ?? []).reduce(0.0) { partial, transaction in
                                                partial + transaction.amount
                                            }
                                            Text(dayTotal, format: .currency(code: currencyCode))
                                                .font(.subheadline)
                                                .foregroundStyle(.secondary)
                                        }
                                        .padding(.vertical, 6)
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }

                Button {
                    isShowingAddSheet = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 58, height: 58)
                        .background(Color.accentColor)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.16), radius: 8, y: 4)
                }
                .accessibilityLabel("Add transaction")
                .padding(.bottom, 18)
            }
            .navigationTitle("SimpleBudget")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        MonthOverviewView(
                            transactions: filteredTransactions,
                            currencyCode: currencyCode
                        )
                    } label: {
                        Label("Months", systemImage: "calendar")
                    }
                }
            }
        }
        .sheet(isPresented: $isShowingAddSheet) {
            AddTransactionView()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
}

struct MonthOverviewView: View {
    let transactions: [Transaction]
    let currencyCode: String

    private var groupedByMonth: [Date: [Transaction]] {
        Dictionary(grouping: transactions) { transaction in
            let components = Calendar.current.dateComponents([.year, .month], from: transaction.date)
            return Calendar.current.date(from: components) ?? transaction.date
        }
    }

    private var sortedMonths: [Date] {
        groupedByMonth.keys.sorted(by: >)
    }

    var body: some View {
        Group {
            if sortedMonths.isEmpty {
                ContentUnavailableView(
                    "No months to show",
                    systemImage: "calendar",
                    description: Text("Add transactions or change your filter.")
                )
            } else {
                List {
                    Section("Months") {
                        ForEach(sortedMonths, id: \.self) { month in
                            NavigationLink {
                                MonthDaysView(
                                    month: month,
                                    transactions: groupedByMonth[month] ?? [],
                                    currencyCode: currencyCode
                                )
                            } label: {
                                HStack {
                                    Text(month, format: .dateTime.month(.wide).year())
                                        .font(.headline)
                                    Spacer()
                                    let monthTotal = (groupedByMonth[month] ?? []).reduce(0.0) { partial, transaction in
                                        partial + transaction.amount
                                    }
                                    Text(monthTotal, format: .currency(code: currencyCode))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 6)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Months")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct MonthDaysView: View {
    let month: Date
    let transactions: [Transaction]
    let currencyCode: String

    @State private var selectedFilter: TransactionFilter = .all

    private var filteredTransactions: [Transaction] {
        switch selectedFilter {
        case .all:
            return transactions
        case .expenses:
            return transactions.filter { $0.category != .income }
        case .income:
            return transactions.filter { $0.category == .income }
        }
    }

    private var incomeTotal: Double {
        filteredTransactions
            .filter { $0.category == .income }
            .reduce(0.0) { $0 + $1.amount }
    }

    private var expenseTotal: Double {
        filteredTransactions
            .filter { $0.category != .income }
            .reduce(0.0) { $0 + $1.amount }
    }

    private var netTotal: Double {
        incomeTotal - expenseTotal
    }

    private var groupedByDay: [Date: [Transaction]] {
        Dictionary(grouping: filteredTransactions) { transaction in
            Calendar.current.startOfDay(for: transaction.date)
        }
    }

    private var sortedDays: [Date] {
        groupedByDay.keys.sorted(by: >)
    }

    var body: some View {
        List {
            Section("Filter") {
                Picker("Filter", selection: $selectedFilter) {
                    ForEach(TransactionFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Summary") {
                SummaryCardView(
                    expenseTotal: expenseTotal,
                    incomeTotal: incomeTotal,
                    netTotal: netTotal,
                    currencyCode: currencyCode
                )
                .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                .listRowBackground(Color.clear)
            }

            if filteredTransactions.isEmpty {
                Section {
                    ContentUnavailableView(
                        "No matching transactions",
                        systemImage: "line.3.horizontal.decrease.circle",
                        description: Text("Try a different filter.")
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            } else {
                Section("Days") {
                    ForEach(sortedDays, id: \.self) { day in
                        NavigationLink {
                            DayTransactionsView(
                                day: day,
                                transactions: groupedByDay[day] ?? [],
                                currencyCode: currencyCode
                            )
                        } label: {
                            HStack {
                                Text(day, format: .dateTime.weekday(.abbreviated).day().month().year())
                                    .font(.headline)
                                Spacer()
                                let dayTotal = (groupedByDay[day] ?? []).reduce(0.0) { partial, transaction in
                                    partial + transaction.amount
                                }
                                Text(dayTotal, format: .currency(code: currencyCode))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(month.formatted(.dateTime.month(.wide).year()))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DayTransactionsView: View {
    @Environment(\.modelContext) private var modelContext

    let day: Date
    let transactions: [Transaction]
    let currencyCode: String

    @State private var selectedTransaction: Transaction?

    private var dayTransactions: [Transaction] {
        transactions.sorted { $0.date > $1.date }
    }

    private var incomeTotal: Double {
        dayTransactions
            .filter { $0.category == .income }
            .reduce(0.0) { $0 + $1.amount }
    }

    private var expenseTotal: Double {
        dayTransactions
            .filter { $0.category != .income }
            .reduce(0.0) { $0 + $1.amount }
    }

    private var netTotal: Double {
        incomeTotal - expenseTotal
    }

    var body: some View {
        List {
            Section("Summary") {
                SummaryCardView(
                    expenseTotal: expenseTotal,
                    incomeTotal: incomeTotal,
                    netTotal: netTotal,
                    currencyCode: currencyCode
                )
                .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                .listRowBackground(Color.clear)
            }

            Section("Expenses") {
                ForEach(dayTransactions) { transaction in
                    Button {
                        selectedTransaction = transaction
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(transaction.title)
                                    .font(.headline)
                                Spacer()
                                Text(transaction.amount, format: .currency(code: currencyCode))
                                    .font(.headline)
                                    .foregroundStyle(transaction.category == .income ? .green : .primary)
                            }

                            HStack {
                                Text(transaction.category.rawValue)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        transaction.category.tintColor.opacity(0.15),
                                        in: Capsule()
                                    )
                                    .foregroundStyle(transaction.category.tintColor)
                                Spacer()
                                Text(transaction.date, format: .dateTime.hour().minute())
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Image(systemName: "chevron.right")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            deleteTransaction(transaction)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(day.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedTransaction) { transaction in
            EditTransactionView(transaction: transaction)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private func deleteTransaction(_ transaction: Transaction) {
        modelContext.delete(transaction)
    }
}

private struct SummaryCardView: View {
    let expenseTotal: Double
    let incomeTotal: Double
    let netTotal: Double
    let currencyCode: String

    var body: some View {
        VStack(spacing: 12) {
            summaryRow(title: "Total spent", value: expenseTotal, tint: .primary)
            Divider()
            summaryRow(title: "Income", value: incomeTotal, tint: .primary)
            Divider()
            summaryRow(title: "Net", value: netTotal, tint: netTotal >= 0 ? .green : .red)
        }
        .padding(14)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.secondary.opacity(0.15), lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private func summaryRow(title: String, value: Double, tint: Color) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value, format: .currency(code: currencyCode))
                .font(.headline)
                .foregroundStyle(tint)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container)
}
