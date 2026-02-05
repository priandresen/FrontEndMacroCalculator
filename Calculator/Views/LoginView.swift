//
//  LoginView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var idText: String = ""

    var body: some View {
        Form {
            Section("Optional") {
                TextField("Name (optional)", text: $name)
                    .textInputAutocapitalization(.words)
            }

            Section("Required") {
                TextField("User ID", text: $idText)
                    .keyboardType(.numberPad)
            }

            Section {
                Button {
                    Task {
                        guard let id = Int64(idText.trimmingCharacters(in: .whitespacesAndNewlines)) else {
                            appState.alertMessage = "Please enter a valid numeric user ID."
                            return
                        }
                        let ok = await appState.login(withUserId: id)
                        if ok { dismiss() }
                    }
                } label: {
                    HStack {
                        Spacer()
                        Text(appState.isLoading ? "Logging In..." : "Log In")
                        Spacer()
                    }
                }
                .disabled(appState.isLoading)
            }
        }
        .navigationTitle("Log In")
    }
}
