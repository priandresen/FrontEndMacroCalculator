//
//  EditFoodLogView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 2/8/26.
//

import SwiftUI

struct EditFoodLogView: View {

    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    let foodLogId: Int64

    @State private var draft: FoodLogDraft?
    @State private var original: FoodLogDTO?
    @State private var didLoadDraft = false

    var body: some View {
        Group {
            if let draftBinding {
                Form {
                    
                    Section("Food") {
                        Text(draftBinding.name.wrappedValue)
                            .font(.headline)
                        
                        if let brand = draftBinding.brand.wrappedValue, !brand.isEmpty {
                            Text(brand)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    Section("Serving") {
                        TextField("Serving size", text: draftBinding.servingSizeText)
                            .keyboardType(.decimalPad)
                        
                        Text("Unit: \(draftBinding.servingUnit.wrappedValue)")
                            .foregroundStyle(.secondary)
                    }
                    
                    // Macros update
                    Section("Macros") {
                        if let m = displayMacros {
                            HStack { Text("Calories"); Spacer(); Text("\(m.cal)") }
                            HStack { Text("Protein"); Spacer(); Text("\(m.p) g") }
                            HStack { Text("Carbs"); Spacer(); Text("\(m.c) g") }
                            HStack { Text("Fat"); Spacer(); Text("\(m.f) g") }
                        } else {
                            Text("Macros unavailable.")
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    Section {
                        HStack {
                            
                            Button {
                                Task {
                                    guard let draft else { return }
                                    await appState.patchFoodLog(using: draft)
                                    dismiss()
                                }
                            } label: {
                                Text(appState.isLoading ? "Saving..." : "Save")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(appState.isLoading)
                            
                            Button(role: .cancel) {
                                dismiss()
                            } label: {
                                Text("Cancel")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .disabled(appState.isLoading)
                        }
                    }
                }
    
            } else {
                ProgressView("Preparing…")
            }
        }
        .navigationTitle("Edit Food")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if !didLoadDraft {
                didLoadDraft = true
                loadDraftFromSelectedDay()
            }
        }
    }

    private func loadDraftFromSelectedDay() {
        guard let log = appState.dailyLog else { return }
        guard let food = log.foodLogs.first(where: { $0.id == foodLogId }) else { return }

        original = food
        draft = FoodLogDraft.fromFoodLog(food)
    }

    //Computed macros shown in UI
    private var displayMacros: (cal: Int, p: Int, c: Int, f: Int)? {
        guard let original, let draft else { return nil }
        guard original.servingSize > 0, draft.servingSize > 0 else { return nil }

        let factor = draft.servingSize / original.servingSize

        func scaled(_ x: Int) -> Int {
            Int((Double(x) * factor).rounded())
        }

        return (
            scaled(original.calories),
            scaled(original.proteinG),
            scaled(original.carbsG),
            scaled(original.fatG)
        )
    }

    private var draftBinding: DraftBinding? {
        guard draft != nil else { return nil }
        return DraftBinding(draft: $draft)
    }

    private struct DraftBinding {

        @Binding var draft: FoodLogDraft?

        var name: Binding<String> { Binding(get: { draft!.name }, set: { draft!.name = $0 }) }
        var brand: Binding<String?> { Binding(get: { draft!.brand }, set: { draft!.brand = $0 }) }

        var servingUnit: Binding<String> { Binding(get: { draft!.servingUnit }, set: { draft!.servingUnit = $0 }) }

        var servingSizeText: Binding<String> {
            Binding(get: { draft!.servingSizeText }, set: { draft!.servingSizeText = $0 })
        }
    }
}
