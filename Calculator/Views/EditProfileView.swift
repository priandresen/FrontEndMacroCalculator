//
//  EditProfileView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import SwiftUI

struct EditUserView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var draft: UserProfileDraft?
    @State private var didLoadDraft = false

    var body: some View {
        Group {
            if let draftBinding = draftBinding {
                Form {
                    Section("Profile") {
                        TextField("Name", text: draftBinding.name)
//                        TextField("Date of Birth (yyyy-MM-dd)", text: draftBinding.dateOfBirth)
//                            .textInputAutocapitalization(.never)
                        
                        DatePicker("Date of Birth:", selection: draftBinding.dateOfBirth, displayedComponents: .date)

                        Picker("Sex", selection: draftBinding.sex) {
                            ForEach(Sex.allCases) { Text($0.displayName).tag($0) }
                        }
                    }

                    Section("Body") {
                        TextField("Weight (kg)", text: draftBinding.weightKgText).keyboardType(.decimalPad)
                        TextField("Height (cm)", text: draftBinding.heightCmText).keyboardType(.decimalPad)
                        TextField("Body Fat (0.0–1.0, optional)", text: draftBinding.bodyFatPercentageText).keyboardType(.decimalPad)
                    }

                    Section("Lifestyle") {
                        Picker("Activity", selection: draftBinding.activityLevel) {
                            ForEach(ActivityLevel.allCases) { Text($0.displayName).tag($0) }
                        }
                        Picker("Goal", selection: draftBinding.goal) {
                            ForEach(Goal.allCases) { Text($0.displayName).tag($0) }
                        }
                        Picker("Intensity", selection: draftBinding.intensity) {
                            ForEach(Intensity.allCases) { Text($0.displayName).tag($0) }
                        }
                    }

                    Section {
                        HStack {
                            Button {
                                Task {
                                    guard let draft else { return }
                                    await appState.patchUser(using: draft)
                                    
                                    dismiss()
                                }
                            } label: {
                                HStack {
                                    Spacer()
                                    Text(appState.isLoading ? "Saving..." : "Save Changes")
                                    Spacer()
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(appState.isLoading)
                            
                            Button(role: .cancel) {
                                dismiss()
                            } label: {
                                HStack {
                                    Spacer()
                                    Text("Cancel")
                                    Spacer()
                                }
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
        .navigationTitle("Edit Settings")
        .task {
            // Initialize draft once from current server state
            if !didLoadDraft {
                didLoadDraft = true
                if let profile = appState.userProfile {
                    draft = UserProfileDraft.fromProfile(profile)
                }
            }
        }
    }

    private var draftBinding: DraftBinding? {
        guard draft != nil else { return nil }
        return DraftBinding(draft: $draft)
    }

    // Helper to bind into optional draft cleanly.
    private struct DraftBinding {
        @Binding var draft: UserProfileDraft?

        var name: Binding<String> { Binding(get: { draft!.name }, set: { draft!.name = $0 }) }
        var sex: Binding<Sex> { Binding(get: { draft!.sex }, set: { draft!.sex = $0 }) }
        var dateOfBirth: Binding<Date> {
            Binding(
                get: { draft!.dateOfBirth },
                set: { draft!.dateOfBirth = $0 }
            )
        }

//        var dateOfBirth: Binding<String> { Binding(get: { draft!.dateOfBirth }, set: { draft!.dateOfBirth = $0 }) }

        var weightKgText: Binding<String> { Binding(get: { draft!.weightKgText }, set: { draft!.weightKgText = $0 }) }
        var heightCmText: Binding<String> { Binding(get: { draft!.heightCmText }, set: { draft!.heightCmText = $0 }) }
        var bodyFatPercentageText: Binding<String> { Binding(get: { draft!.bodyFatPercentageText }, set: { draft!.bodyFatPercentageText = $0 }) }

        var activityLevel: Binding<ActivityLevel> { Binding(get: { draft!.activityLevel }, set: { draft!.activityLevel = $0 }) }
        var goal: Binding<Goal> { Binding(get: { draft!.goal }, set: { draft!.goal = $0 }) }
        var intensity: Binding<Intensity> { Binding(get: { draft!.intensity }, set: { draft!.intensity = $0 }) }
    }
}

