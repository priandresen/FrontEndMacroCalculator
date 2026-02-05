//
//  MacroBarView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import SwiftUI

struct MacroBarView: View {
    let title: String
    let value: Double
    let maxValue: Double   

    private var progress: Double {
        guard maxValue > 0 else { return 0 }
        return min(Swift.max(value / maxValue, 0), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text("\(Int(value))")
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: progress)
        }
    }
}
