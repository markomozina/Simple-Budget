//
//  EditTransactionView.swift
//  SimpleBudget
//

import SwiftUI
import SwiftData

struct EditTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let transaction: Transaction

    @State private var amountText: String
    @State private var title: String
    @State private var category: TransactionCategory
    @State private var date: Date

    init(transaction: Transaction) {
        self.transaction = transaction
        _amountText = State(initialValue: String(format: "%.2f", transaction.amount))
        _title = State(initialValue: transaction.title)
        _category = State(initialValue: transaction.category)
        _date = State(initialValue: transaction.date)
    }

    private var parsedAmount: Double? {
        Double(amountText.replacingOccurrences(of: ",", with: "."))
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isAmountInvalid: Bool {
        !amountText.isEmpty && parsedAmount == nil
    }

    private var isTitleInvalid: Bool {
        !title.isEmpty && trimmedTitle.isEmpty
    }

    private var isSaveDisabled: Bool {
        parsedAmount == nil || trimmedTitle.isEmpty
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                TextField("0.00", text: $amountText)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)

                if isAmountInvalid {
                    Text("Enter a valid number (for example 12.50)")
                        .font(.caption)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                TextField("Transaction title", text: $title)
                    .textInputAutocapitalization(.words)

                if isTitleInvalid {
                    Text("Title cannot be only spaces")
                        .font(.caption)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Picker("Category", selection: $category) {
                    ForEach(TransactionCategory.allCases, id: \.self) { option in
                        Text(option.rawValue)
                            .tag(option)
                    }
                }
                .pickerStyle(.menu)

                DatePicker("Date", selection: $date, displayedComponents: .date)
                    .datePickerStyle(.compact)

                Button("Save", action: saveChanges)
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    .disabled(isSaveDisabled)

                Spacer(minLength: 0)
            }
            .padding(20)
            .navigationTitle("Edit Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func saveChanges() {
        guard let amount = parsedAmount else { return }

        transaction.title = trimmedTitle
        transaction.amount = amount
        transaction.category = category
        transaction.date = date

        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    EditTransactionView(
        transaction: Transaction(
            title: "Coffee",
            amount: 4.5,
            category: .diningAndCoffee,
            date: Date()
        )
    )
    .modelContainer(PreviewData.container)
}
