////
////  HomeView.swift
////  Calculator
////
////  Created by Priscilla Andresen on 1/28/26.
////
//
//
//import SwiftUI
//
//struct HomeView: View {
//    @EnvironmentObject private var appState: AppState
//
//    var body: some View {
//        VStack(spacing: 16) {
//            if appState.isLoading && appState.activeMacros == nil {
//                ProgressView("Loading…")
//            } else if let macros = appState.activeMacros{
//                VStack(alignment: .leading, spacing: 12) {
//                    Text("Today's Macros")
//                        .font(.title2).bold()
//                    
//                    
//                    MacroBarView(title: "Calories",
//                                 value: Double(macros.calorieTarget),
//                                 maxValue: Double(macros.calorieTarget))
//                    MacroBarView(title: "Protein", value: Double(macros.proteinG), maxValue: Double(macros.proteinG))
//                    MacroBarView(title: "Carbs", value: Double(macros.carbsG), maxValue: Double(macros.carbsG))
//                    MacroBarView(title: "Fat", value: Double(macros.fatG), maxValue: Double(macros.fatG))
//
//
//                }
//                .padding()
//            } else {
//                ContentUnavailableView("No Macros", systemImage: "chart.bar", description: Text("Log in to see your active macro goal."))
//            }
//
//            Spacer()
//        }
//        .navigationTitle("Home")
//        .toolbar {
//            ToolbarItem(placement: .topBarTrailing) {
//                Button {
//                    Task { await appState.refreshFromServer() }
//                } label: {
//                    Image(systemName: "arrow.clockwise")
//                }
//                .disabled(appState.isLoading || appState.userId == nil)
//            }
//        }
//    }
//}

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

                // Daily log is optional in AppState — default consumed values to 0 when nil.
                let consumedCalories = Double(appState.dailyLog?.totalCalories ?? 0)
                let consumedProtein  = Double(appState.dailyLog?.totalProteinG ?? 0)
                let consumedCarbs    = Double(appState.dailyLog?.totalCarbsG ?? 0)
                let consumedFat      = Double(appState.dailyLog?.totalFatG ?? 0)

                let targetCalories = Double(macros.calorieTarget)
                let targetProtein  = Double(macros.proteinG)
                let targetCarbs    = Double(macros.carbsG)
                let targetFat      = Double(macros.fatG)

                VStack(alignment: .leading, spacing: 12) {
                    
                    //                    MacroBarView(
                    //                        title: "Calories",
                    //                        value: consumedCalories,
                    //                        maxValue: targetCalories
                    //                    )
                    //                    MacroBarView(
                    //                        title: "Protein",
                    //                        value: consumedProtein,
                    //                        maxValue: targetProtein
                    //                    )
                    //                    MacroBarView(
                    //                        title: "Carbs",
                    //                        value: consumedCarbs,
                    //                        maxValue: targetCarbs
                    //                    )
                    //                    MacroBarView(
                    //                        title: "Fat",
                    //                        value: consumedFat,
                    //                        maxValue: targetFat
                    //                    )
                }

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
