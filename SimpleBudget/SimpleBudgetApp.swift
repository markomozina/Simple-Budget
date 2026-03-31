//
//  SimpleBudgetApp.swift
//  SimpleBudget
//
//  Created by Marko Mozina on 30. 3. 2026.
//

import SwiftUI
import SwiftData

@main
struct SimpleBudgetApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Transaction.self)
    }
}
