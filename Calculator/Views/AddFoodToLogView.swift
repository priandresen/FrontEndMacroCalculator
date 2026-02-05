//
//  AddFoodToLogView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 2/2/26.
//


import SwiftUI

struct AddFoodToLogView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    let fdcId: Int64

    @State private var servingSizeText: String = ""

    var body: some View {
        Form {
            Section("Food") {
                if appState.isLoadingFoodDetails {
                    ProgressView()
                } else if let details = appState.selectedFoodDetails {
                    Text(details.name)
                    if let brand = details.brand, !brand.isEmpty {
                        Text(brand).foregroundStyle(.secondary)
                    }
                } else {
                    Text("Unable to load food details.")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Serving Size") {
                TextField("Serving size", text: $servingSizeText)
                    .keyboardType(.decimalPad)

                if let details = appState.selectedFoodDetails {
                    if let base = details.servingSize, let unit = details.servingUnit, base > 0 {
                        Text("USDA baseline: \(base, specifier: "%.0f") \(unit)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("USDA baseline serving not provided.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
//
//            Section("Macros") {
//                if let details = appState.selectedFoodDetails {
//                    macroRow("Calories", details.calories, unit: "kcal")
//                    macroRow("Protein", details.protein, unit: "g")
//                    macroRow("Carbs", details.carbs, unit: "g")
//                    macroRow("Fat", details.fat, unit: "g")
//                } else {
//                    Text("No macro data.")
//                        .foregroundStyle(.secondary)
//                }
//            }
            
            Section("Macros for your serving") {
                if let details = appState.selectedFoodDetails {

                    if previewFactor == nil {
                        // Explain why preview isn't available yet
                        if userServingSize == nil || (userServingSize ?? 0) <= 0 {
                            Text("Enter a serving size to preview macros.")
                                .foregroundStyle(.secondary)
                        } else if details.servingSize == nil || (details.servingSize ?? 0) <= 0 {
                            Text("Preview unavailable: USDA baseline serving size is missing.")
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Preview unavailable.")
                                .foregroundStyle(.secondary)
                        }

                        // You can still show USDA baseline macros as reference if you want:
                        macroRow("Calories (USDA)", details.calories, unit: "kcal")
                        macroRow("Protein (USDA)", details.protein, unit: "g")
                        macroRow("Carbs (USDA)", details.carbs, unit: "g")
                        macroRow("Fat (USDA)", details.fat, unit: "g")

                    } else {
                        // Show scaled preview (based on user's serving size vs USDA serving size)
                        macroRow("Calories", scaled(details.calories), unit: "kcal")
                        macroRow("Protein", scaled(details.protein), unit: "g")
                        macroRow("Carbs", scaled(details.carbs), unit: "g")
                        macroRow("Fat", scaled(details.fat), unit: "g")
                    }

                } else {
                    Text("No macro data.")
                        .foregroundStyle(.secondary)
                }
            }

            

            Section {
                Button("Add to Log") {
                    Task {
                        guard let serving = Double(servingSizeText), serving > 0 else {
                            appState.alertMessage = "Enter a valid serving size."
                            return
                        }
                        let ok = await appState.addFoodToTodayLog(fdcId: fdcId, servingSize: serving)
                        if ok { dismiss() }
                    }
                }
                .disabled(appState.selectedFoodDetails == nil)
            }
        }
        .navigationTitle("Add Food")
        .task {
            await appState.loadFoodDetails(fdcId: fdcId)
        }
    }

    private var userServingSize: Double? {
        Double(servingSizeText.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    private var previewFactor: Double? {
        guard let details = appState.selectedFoodDetails else { return nil }
        guard let input = userServingSize, input > 0 else { return nil }
        guard let usdaBase = details.servingSize, usdaBase > 0 else { return nil }
        return input / usdaBase
    }

    private func scaled(_ base: Double?) -> Double? {
        guard let base, let factor = previewFactor else { return nil }
        return base * factor
    }

    
    private func macroRow(_ label: String, _ value: Double?, unit: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            if let v = value {
                Text("\(v, specifier: "%.0f") \(unit)")
                    .foregroundStyle(.secondary)
            } else {
                Text("—")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
