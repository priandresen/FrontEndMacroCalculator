//
//  CreateUserView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import SwiftUI

struct CreateUserView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var dateOfBirth: Date = Calendar.current.date(byAdding: .year, value: -25, to: .now) ?? .now
    @State private var sex: Sex = .female
    @State private var weightKgText: String = ""
    @State private var heightCmText: String = ""
    @State private var activity: ActivityLevel = .moderate
    @State private var goal: Goal = .maintain
    @State private var intensity: Intensity = .recommended
    @State private var bodyFatText: String = ""

    var body: some View {
        Form {
            Section("Profile") {
                TextField("Name", text: $name)
//                TextField("Date of Birth (yyyy-MM-dd)", text: $dateOfBirth)
//                    .textInputAutocapitalization(.never)
                
                DatePicker(
                    "Date of Birth:",
                    selection: $dateOfBirth,
                    in: ...Date.now,
                    displayedComponents: .date
                )


                Picker("Sex", selection: $sex) {
                    ForEach(Sex.allCases) { Text($0.displayName).tag($0) }
                }
            }

            Section("Body") {
                TextField("Weight (kg)", text: $weightKgText)
                    .keyboardType(.decimalPad)
                TextField("Height (cm)", text: $heightCmText)
                    .keyboardType(.decimalPad)
                TextField("Body Fat (0.0–1.0, optional)", text: $bodyFatText)
                    .keyboardType(.decimalPad)
            }

            Section("Lifestyle") {
                Picker("Activity Level", selection: $activity) {
                    ForEach(ActivityLevel.allCases) { Text($0.displayName).tag($0) }
                }
                Picker("Goal", selection: $goal) {
                    ForEach(Goal.allCases) { Text($0.displayName).tag($0) }
                }
                Picker("Intensity", selection: $intensity) {
                    ForEach(Intensity.allCases) { Text($0.displayName).tag($0) }
                }
            }

            Section {
                Button {
                    Task {
                        guard let payload = validateAndCreatePayload() else { return }
                        let ok = await appState.createNewUser(payload)
                        if ok { dismiss() }
                    }
                } label: {
                    HStack {
                        Spacer()
                        Text(appState.isLoading ? "Creating..." : "Create User")
                        Spacer()
                    }
                }
                .disabled(appState.isLoading)
            }
        }
        .navigationTitle("Create User")
    }

    private func validateAndCreatePayload() -> CreateUserProfileDTO? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            appState.alertMessage = "Name is required."
            return nil
        }

        guard let weight = Double(weightKgText), weight > 0 else {
            appState.alertMessage = "Weight must be a number greater than 0."
            return nil
        }

        guard let height = Double(heightCmText), height > 0 else {
            appState.alertMessage = "Height must be a number greater than 0."
            return nil
        }

        let bfTrim = bodyFatText.trimmingCharacters(in: .whitespacesAndNewlines)
        let bf: Double?
        if bfTrim.isEmpty {
            bf = nil
        } else if let v = Double(bfTrim), (0.0...1.0).contains(v) {
            bf = v
        } else {
            appState.alertMessage = "Body fat must be between 0.0 and 1.0."
            return nil
        }

        return CreateUserProfileDTO(
            name: trimmedName,
            dateOfBirth: DateFormatters.apiDate.string(from: dateOfBirth),
            sex: sex,
            weightKg: weight,
            heightCm: height,
            activityLevel: activity,
            goal: goal,
            intensity: intensity,
            bodyFatPercentage: bf
        )
    }
}
