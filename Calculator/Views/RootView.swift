//
//  RootView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        Group {
            if appState.userId == nil {
                NavigationStack {
                    AuthGateView()
                }
            } else {
                MainTabView()
                    .task {
                        // Refresh when entering the main app (server is source of truth)
                        await appState.refreshFromServer()
                    }
            }
        }
        .alert("Notice", isPresented: Binding(
            get: { appState.alertMessage != nil },
            set: { newValue in
                if !newValue { appState.alertMessage = nil }
            }
        )) {
            Button("OK", role: .cancel) { appState.alertMessage = nil }
        } message: {
            Text(appState.alertMessage ?? "")
        }
    }
}

private struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack { HomeView() }
                .tabItem { Label("Home", systemImage: "house") }

            NavigationStack { AddLogView() }
                .tabItem { Label("Add Log", systemImage: "plus.circle") }

            NavigationStack { DiaryView() }
                .tabItem { Label("Diary", systemImage: "book") }

            NavigationStack { UserView() }
                .tabItem { Label("User", systemImage: "person") }
        }
    }
}
