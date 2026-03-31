//
//  PreviewData.swift
//  SimpleBudget
//

import Foundation
import SwiftData

#if DEBUG
enum PreviewData {
    static let container: ModelContainer = {
        let schema = Schema([Transaction.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)

        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            let context = ModelContext(container)

            let samples: [Transaction] = [
                Transaction(title: "Coffee", amount: 4.5, category: .diningAndCoffee, date: Date().addingTimeInterval(-3600)),
                Transaction(title: "Groceries", amount: 63.2, category: .groceries, date: Date().addingTimeInterval(-86_400)),
                Transaction(title: "Rent", amount: 1200, category: .billsAndHousing, date: Date().addingTimeInterval(-172_800))
            ]

            for transaction in samples {
                context.insert(transaction)
            }

            try? context.save()
            return container
        } catch {
            fatalError("Could not create preview container: \(error)")
        }
    }()
}
#endif
