//
//  UserView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import SwiftUI

struct UserView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(spacing: 16) {
            if appState.isLoading && appState.userProfile == nil {
                ProgressView("Loading…")
            } else if let profile = appState.userProfile {
                Form {
                    Section("User") {
                        LabeledContent("ID", value: String(profile.id))
                        LabeledContent("Name", value: profile.name)
                        LabeledContent("Sex", value: profile.sex.displayName)
                        LabeledContent("DOB", value: profile.dateOfBirth)
                    }

                    Section("Body") {
                        LabeledContent("Weight (kg)", value: String(format: "%.2f", profile.weightKg))
                        LabeledContent("Height (cm)", value: String(format: "%.2f", profile.heightCm))
                        LabeledContent("Body Fat", value: profile.bodyFatPercentage.map { String(format: "%.2f", $0) } ?? "—")
                    }

                    Section("Lifestyle") {
                        LabeledContent("Activity", value: profile.activityLevel.displayName)
                        LabeledContent("Goal", value: profile.goal.displayName)
                        LabeledContent("Intensity", value: profile.intensity.displayName)
                    }

                    Section {
                        NavigationLink("Edit Settings") {
                            EditUserView()
                        }

                        Button(role: .destructive) {
                            appState.logOff()
                        } label: {
                            Text("Log Off")
                        }
                    }
                }
            } else {
                // Should not happen because RootView gates, but safe anyway
                ContentUnavailableView("Not logged in", systemImage: "person", description: Text("Log in to view and edit your profile."))
            }
        }
        .navigationTitle("User")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { await appState.refreshFromServer() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(appState.isLoading || appState.userId == nil)
            }
        }
    }
}
