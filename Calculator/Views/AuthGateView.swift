//
//  AuthGateView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import SwiftUI

struct AuthGateView: View {
    var body: some View {
        List {
            Section {
                NavigationLink("Log In") {
                    LoginView()
                }
                NavigationLink("Create New User") {
                    CreateUserView()
                }
            } footer: {
                Text("The app requires a user ID.")
            }
        }
        .navigationTitle("Welcome")
    }
}
