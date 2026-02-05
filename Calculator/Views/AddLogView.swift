//
//  AddLogView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import SwiftUI

struct AddLogView: View {
    @EnvironmentObject private var appState: AppState
    @State private var food: String = ""

    var body: some View {
        Form {
            Section("Add Log") {
                TextField("Search food", text: $food)
                    .submitLabel(.search)
                    .onSubmit {
                        Task { await appState.searchFoods(query: food) }
                    }
            }

            Section("Results") {
                if appState.isSearchingFood {
                    ProgressView()
                } else if appState.foodSearchResults.isEmpty {
                    Text("No results")
                } else {
                    ForEach(appState.foodSearchResults) { item in
                        NavigationLink {
                            AddFoodToLogView(fdcId: item.foodId)
                                .environmentObject(appState)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name.sentenceCased)
                                    .font(.headline)

                                if let brand = item.brand, !brand.isEmpty {
                                    Text(brand.sentenceCased)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }

                                HStack(spacing: 8) {
                                    if let size = item.servingSize, let unit = item.servingUnit, !unit.isEmpty {
                                        Text("\(size, specifier: "%.0f") \(unit)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    } else if let size = item.servingSize {
                                        Text("\(size, specifier: "%.0f")")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    } else {
                                        Text("Serving size unavailable")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }

                                    Text("•")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)

                                    if let kcal = item.calories {
                                        Text("\(kcal, specifier: "%.0f") kcal")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    } else {
                                        Text("Calories unavailable")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Add Log")
    }
}




#Preview {
    AddLogView()
        .environmentObject(AppState())
}
