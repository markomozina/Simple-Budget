//
//  AddTransactionView.swift
//  SimpleBudget
//

import SwiftUI
import SwiftData

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var amountText = ""
    @State private var title = ""
    @State private var category: TransactionCategory = .groceries
    @State private var date = Date()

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

                Button("Save", action: saveTransaction)
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    .disabled(isSaveDisabled)

                Spacer(minLength: 0)
            }
            .padding(20)
            .navigationTitle("Add Transaction")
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

    private func saveTransaction() {
        guard let amount = parsedAmount else { return }

        let transaction = Transaction(
            title: trimmedTitle,
            amount: amount,
            category: category,
            date: date
        )

        modelContext.insert(transaction)
        dismiss()
    }
}

#Preview {
    AddTransactionView()
        .modelContainer(PreviewData.container)
}
