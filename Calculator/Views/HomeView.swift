//
//  HomeView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(spacing: 16) {

            if appState.isLoading && appState.activeMacros == nil {
                ProgressView("Loading…")
            } else if let macros = appState.activeMacros {

                let consumedCalories = Double(appState.dailyLog?.totalCalories ?? 0)
                let consumedProtein  = Double(appState.dailyLog?.totalProteinG ?? 0)
                let consumedCarbs    = Double(appState.dailyLog?.totalCarbsG ?? 0)
                let consumedFat      = Double(appState.dailyLog?.totalFatG ?? 0)

                HStack {
                    
                    VStack(spacing: 0) {
                        
                        MacroDonutChart(
                            title: "Calories",
                            consumed: Int(consumedCalories),
                            target: macros.calorieTarget,
                            unit: "cal"
                        )
                        .padding(10)
                        MacroDonutChart(
                            title: "Protein",
                            consumed: Int(consumedProtein),
                            target: macros.proteinG,
                            unit: "g"
                        )
                    }
                    
                    VStack(spacing: 0) {
                        
                        MacroDonutChart(
                            title: "Carbs",
                            consumed: Int(consumedCarbs),
                            target: macros.carbsG,
                            unit: "g"
                        )
                        .padding(10)
                        MacroDonutChart(
                            title: "Fat",
                            consumed: Int(consumedFat),
                            target: macros.fatG,
                            unit: "g"
                        )
                        
                    }
                }
                .padding()

            } else {
                ContentUnavailableView(
                    "No Macros",
                    systemImage: "chart.bar",
                    description: Text("Log in to see your active macro goal.")
                )
            }

            Spacer()
        }
        .navigationTitle("Today's Macros")
    }
}


#Preview {
    HomeView()
        .environmentObject(AppState())
}
