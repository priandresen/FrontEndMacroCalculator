//
//  DonutChartView.swift
//  Calculator
//
//  Created by Priscilla Andresen on 2/4/26.
//

//
//import SwiftUI
//import Charts
//
//struct MacroDonutChart: View {
//    let title: String
//    let consumed: Int
//    let target: Int
//    let unit: String
//    
//    private var remaining: Int {
//        max(target - consumed, 0)
//    }
//    
//    private var isOver: Bool {
//        consumed > target && target > 0
//    }
//    
//    private var progress: Double {
//        guard target > 0 else { return 0 }
//        return min(Double(consumed) / Double(target), 1)
//    }
//    
//    var body: some View {
//        
//        VStack(spacing: 10) {
//            
//            ZStack {
//                Chart {
//                    // Consumed
//                    SectorMark(
//                        angle: .value("Consumed", min(consumed, target)),
//                        innerRadius: .ratio(0.65),
//                        angularInset: 1
//                    )
//                    .foregroundStyle(.blue)
//                    
//                    if remaining > 0 {
//                        SectorMark(
//                            angle: .value("Remaining", remaining),
//                            innerRadius: .ratio(0.65),
//                            angularInset: 1
//                        )
//                        .foregroundStyle(.gray.opacity(0.25))
//                    }
//                }
//                .chartLegend(.hidden)
//                .frame(width: 120, height: 120)
//                
//                // Center label
//                VStack(spacing: 2) {
//                    
//                    if target > 0 {
//                        Text(subtitleText)
//                            .font(.caption2)
//                            .foregroundStyle(isOver ? .red : .secondary)
//                            .multilineTextAlignment(.center)
//                    }
//                }
//                
//                VStack(spacing: 2) {
//                    Text(title)
//                        .font(.headline)
//                        .foregroundStyle(.primary)
//                    
//                    Text("\(consumed) / \(target) \(unit)")
//                        .font(.subheadline)
//                        .monospacedDigit()
//                        .foregroundStyle(.secondary)
//                }
//            }
//            .padding(.vertical, 12)
//            .padding(.horizontal, 16)
//            .background(
//                RoundedRectangle(cornerRadius: 16, style: .continuous)
//                    .fill(Color(.systemBackground))
//            )
//            .shadow(radius: 8)
//        }
//                    
//                    
////                Spacer()
////                    
////                Text(title)
////                    .font(.headline)
////                    .foregroundStyle(.primary)
////                
////                Text("\(consumed) / \(target) \(unit)")
////                    .font(.subheadline)
////                    .monospacedDigit()
////            
////                }
////                .padding(.vertical, 12)
////                .padding(.horizontal, 20)
////                .background(
////                    RoundedRectangle(cornerRadius: 16, style: .continuous)
////                        .fill(Color(.systemBackground))
////                )
////                .shadow(radius: 8)
////            }
//////        .background(
//////                    RoundedRectangle(cornerRadius: 16, style: .continuous)
//////                        .fill(Color(.systemBackground))
//////                )
//////                .shadow(radius: 8)
////    
////}
//    
//    private var subtitleText: String {
//        if isOver {
//            return "\(consumed - target) \(unit) over"
//        } else {
//            return "\(remaining) \(unit) left"
//        }
//    }
//}



import SwiftUI
import Charts

struct MacroDonutChart: View {
    let title: String
    let consumed: Int
    let target: Int
    let unit: String

    private var remaining: Int { max(target - consumed, 0) }
    private var isOver: Bool { consumed > target && target > 0 }

    var body: some View {
        VStack(spacing: 10) {

            // Donut + center label (ONLY these belong in the ZStack)
            ZStack {
                Chart {
                    SectorMark(
                        angle: .value("Consumed", min(consumed, target)),
                        innerRadius: .ratio(0.65),
                        angularInset: 1
                    )
                    .foregroundStyle(.blue)

                    if remaining > 0 {
                        SectorMark(
                            angle: .value("Remaining", remaining),
                            innerRadius: .ratio(0.65),
                            angularInset: 1
                        )
                        .foregroundStyle(.gray.opacity(0.25))
                    }
                }
                .chartLegend(.hidden)
                .frame(width: 120, height: 120)

                if target > 0 {
                    Text(subtitleText)
                        .font(.caption2)
                        .foregroundStyle(isOver ? .red : .secondary)
                        .multilineTextAlignment(.center)
                }
            }

            // ✅ Outside text (NOT in the ZStack)
            VStack(spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text("\(consumed) / \(target) \(unit)")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.systemBackground))
        )
        .shadow(radius: 8)
    }

    private var subtitleText: String {
        if isOver {
            return "\(consumed - target) \(unit) over"
        } else {
            return "\(remaining) \(unit) left"
        }
    }
}





#Preview {
    let macros = MacroGoalDTO(
        id: 1,
        calorieTarget: 2100,
        proteinG: 156,
        carbsG: 240,
        fatG: 58,
        isActive: true
    )

    let log = DailyLogDTO(
        id: 10,
        userProfileId: 1,
        logDate: "2026-02-04",
        foodLogs: [],
        totalCalories: 1780,
        totalProteinG: 140,
        totalCarbsG: 210,
        totalFatG: 62
    )

    HStack {
        
        VStack(spacing: 0) {
            
            MacroDonutChart(
                title: "Calories",
                consumed: log.totalCalories,
                target: macros.calorieTarget,
                unit: "kcal"
            )
            .padding(10)
            
            MacroDonutChart(
                title: "Protein",
                consumed: log.totalProteinG,
                target: macros.proteinG,
                unit: "g"
            )
        }

        VStack (spacing: 0){
            MacroDonutChart(
                title: "Carbs",
                consumed: log.totalCarbsG,
                target: macros.carbsG,
                unit: "g"
            )
            .padding(10)
            
            MacroDonutChart(
                title: "Fat",
                consumed: log.totalFatG,
                target: macros.fatG,
                unit: "g"
            )
        }
    }
}
