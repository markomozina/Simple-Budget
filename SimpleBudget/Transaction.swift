//
//  Transaction.swift
//  SimpleBudget
//

import Foundation
import SwiftData

@Model
final class Transaction {
    var title: String
    var amount: Double
    var date: Date
    var category: TransactionCategory

    init(
        title: String,
        amount: Double,
        category: TransactionCategory,
        date: Date = Date()
    ) {
        self.title = title
        self.amount = amount
        self.category = category
        self.date = date
    }
}
