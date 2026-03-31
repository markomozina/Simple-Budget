//
//  TransactionCategory.swift
//  SimpleBudget
//

import Foundation
import SwiftUI

enum TransactionCategory: String, Codable, CaseIterable {
    case groceries = "🛒 Groceries"
    case diningAndCoffee = "🍽️ Dining & Coffee"
    case transport = "🚗 Transport"
    case billsAndHousing = "🏠 Bills & Housing"
    case shopping = "🛍️ Shopping"
    case entertainment = "🍿 Entertainment"
    case health = "🏥 Health"
    case income = "💵 Income"

    var tintColor: Color {
        switch self {
        case .groceries:
            return .green
        case .diningAndCoffee:
            return .orange
        case .transport:
            return .blue
        case .billsAndHousing:
            return .indigo
        case .shopping:
            return .pink
        case .entertainment:
            return .purple
        case .health:
            return .red
        case .income:
            return .mint
        }
    }
}
