//
//  DiaryView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import SwiftUI

struct DiaryView: View {
    @EnvironmentObject private var appState: AppState

    private var dateLabel: String {
        DateFormatters.apiDate.string(from: appState.selectedLogDate)
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            if appState.isLoading {
                ProgressView().padding()
            }

            content
        }
        .navigationTitle("Diary")
        .navigationBarTitleDisplayMode(.inline)
        .task {
  
            await appState.loadDailyLog(for: appState.selectedLogDate)
        }
        .alert("Error", isPresented: Binding(
            get: { appState.alertMessage != nil },
            set: { if !$0 { appState.alertMessage = nil } }
        )) {
            Button("OK", role: .cancel) { appState.alertMessage = nil }
        } message: {
            Text(appState.alertMessage ?? "")
        }
    }

    private var header: some View {
        HStack {
            Button {
                Task { await appState.goToPreviousDay() }
            } label: {
                Image(systemName: "chevron.left")
                    .padding(8)
            }

            Spacer()

            DatePicker(
                "",
                selection: $appState.selectedLogDate,
                displayedComponents: .date
            )
            .labelsHidden()
            .onChange(of: appState.selectedLogDate) { _, newValue in
                Task { await appState.loadDailyLog(for: newValue) }
            }

//            Text(dateLabel)
//                .font(.subheadline)
//                .foregroundStyle(.secondary)
//                .padding(.leading, 8)

            Spacer()

            Button {
                Task { await appState.goToNextDay() }
            } label: {
                Image(systemName: "chevron.right")
                    .padding(8)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private var content: some View {
        Group {
            if let log = appState.dailyLog {
                List {
                    if log.foodLogs.isEmpty {
                        Text("No foods logged for this day.")
                            .foregroundStyle(.secondary)
                    } else {
                        Section("Foods") {
                            ForEach(log.foodLogs, id: \.id) { item in
                                NavigationLink {
                                    EditFoodLogView(foodLogId: item.id)
                                } label: {
                                    foodRow(item)
                                }
                            }
//                            ForEach(log.foodLogs, id: \.id) { item in
//                                foodRow(item)
//                            }
//                            .onDelete { indexSet in
//                                delete(indexSet: indexSet, log: log)
//                            }
                        }

                        Section("Totals") {
                            HStack {
                                Text("Calories")
                                Spacer()
                                Text("\(log.totalCalories)")
                                    .foregroundStyle(.secondary)
                            }
                            HStack {
                                Text("Protein")
                                Spacer()
                                Text("\(log.totalProteinG) g")
                                    .foregroundStyle(.secondary)
                            }
                            HStack {
                                Text("Carbs")
                                Spacer()
                                Text("\(log.totalCarbsG) g")
                                    .foregroundStyle(.secondary)
                            }
                            HStack {
                                Text("Fat")
                                Spacer()
                                Text("\(log.totalFatG) g")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            } else {
                Text("No log loaded.")
                    .foregroundStyle(.secondary)
                    .padding()
            }
        }
    }

    private func foodRow(_ item: FoodLogDTO) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name.sentenceCased)
                    .font(.body)
                Text("\(item.proteinG) g protein")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(item.calories) cal")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private func delete(indexSet: IndexSet, log: DailyLogDTO) {
        for index in indexSet {
            let item = log.foodLogs[index]
            let foodLogId = item.id
            Task {
                await appState.deleteFoodFromSelectedDay(foodLogId: foodLogId)
            }
        }
    }
}
