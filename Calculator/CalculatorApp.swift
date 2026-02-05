//
//  CalculatorApp.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//

import SwiftUI

@main
struct MacroCalculatorApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
        }
    }
}

