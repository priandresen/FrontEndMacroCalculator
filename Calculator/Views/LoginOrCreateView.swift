//
//  LoginOrCreateView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import SwiftUI

struct LoginOrCreateView: View {
    var body: some View {
        List {
            NavigationLink {
                LoginView()
            } label: {
                Label("Log In", systemImage: "person.badge.key")
            }

            NavigationLink {
                CreateUserView()
            } label: {
                Label("Create New User", systemImage: "person.badge.plus")
            }
        }
    }
}
