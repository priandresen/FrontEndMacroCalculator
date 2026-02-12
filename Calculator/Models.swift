import Foundation

// Enums
enum Sex: String, Codable, CaseIterable, Identifiable {
    case male = "MALE"
    case female = "FEMALE"
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .male: return "Male"
        case .female: return "Female"
        }
    }
}

enum ActivityLevel: String, Codable, CaseIterable, Identifiable {
    case sedentary = "SEDENTARY"
    case moderate = "MODERATE"
    case active = "ACTIVE"
    case veryActive = "VERY_ACTIVE"
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .sedentary: return "Sedentary"
        case .moderate: return "Moderate"
        case .active: return "Active"
        case .veryActive: return "Very Active"
        }
    }
}

enum Goal: String, Codable, CaseIterable, Identifiable {
    case loseFat = "LOSE_FAT"
    case gainMuscle = "GAIN_MUSCLE"
    case maintain = "MAINTAIN"
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .loseFat: return "Lose Fat"
        case .gainMuscle: return "Gain Muscle"
        case .maintain: return "Maintain"
        }
    }
}

enum Intensity: String, Codable, CaseIterable, Identifiable {
    case recommended = "RECOMMENDED"
    case intense = "INTENSE"
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .recommended: return "Recommended"
        case .intense: return "Intense"
        }
    }
}

// DTOs

struct UserProfileDTO: Codable, Equatable, Sendable {
    let id: Int64
    var name: String
    var sex: Sex
    var dateOfBirth: String // ISO yyyy-MM-dd
    var weightKg: Double
    var heightCm: Double
    var activityLevel: ActivityLevel
    var goal: Goal
    var intensity: Intensity
    var bodyFatPercentage: Double?
}

struct MacroGoalDTO: Codable, Equatable, Sendable {
    let id: Int64?
    var calorieTarget: Int
    var proteinG: Int
    var carbsG: Int
    var fatG: Int
    var isActive: Bool
}

struct CreateUserProfileDTO: Codable, Sendable {
    var name: String
    var dateOfBirth: String // yyyy-MM-dd
    var sex: Sex
    var weightKg: Double
    var heightCm: Double
    var activityLevel: ActivityLevel
    var goal: Goal
    var intensity: Intensity
    var bodyFatPercentage: Double?
}

struct DailyLogDTO: Decodable, Identifiable {
    let id: Int64?
    let userProfileId: Int64
    let logDate: String
    let foodLogs: [FoodLogDTO]

    let totalCalories: Int
    let totalProteinG: Int
    let totalCarbsG: Int
    let totalFatG: Int
}

struct FoodSearchResultDTO: Decodable, Identifiable {
    let foodId: Int64
    let name: String
    let brand: String?
    let source: String?
    let servingSize: Double?
    let servingUnit: String?
    let calories: Double?

    var id: Int64 { foodId }
}

struct FoodDetailsDTO: Decodable {
    let name: String
    let brand: String?
    let calories: Double?
    let protein: Double?
    let carbs: Double?
    let fat: Double?
    let servingSize: Double?
    let servingUnit: String?
}

struct AddFoodRequestDTO: Encodable {
    let fdcId: Int64
    let servingSize: Double
}


struct UpdateFoodLogDTO: Codable, Sendable {
    var servingSize: Double?
}


struct FoodLogDTO: Decodable, Identifiable {
    let id: Int64
    let usdaId: Int64?
    let name: String
    let brand: String?
    let servingSize: Double
    let servingUnit: String

    let calories: Int
    let proteinG: Int
    let carbsG: Int
    let fatG: Int
}


struct UpdateUserProfileDTO: Codable, Sendable {
    var name: String?
    var sex: Sex?
    var dateOfBirth: String?
    var weightKg: Double?
    var heightCm: Double?
    var activityLevel: ActivityLevel?
    var goal: Goal?
    var intensity: Intensity?
    var bodyFatPercentage: Double?
}
struct CreateUserIdResponseDTO: Codable, Sendable {
    let userProfile: CreatedUserProfileIdDTO

    struct CreatedUserProfileIdDTO: Codable, Sendable {
        let id: Int64
    }
}


enum DateFormatters {
    static let apiDate: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}


// Drafts

struct UserProfileDraft: Equatable, Sendable {
    var name: String
    var sex: Sex
    var dateOfBirth: Date // yyyy-MM-dd
    var weightKgText: String
    var heightCmText: String
    var activityLevel: ActivityLevel
    var goal: Goal
    var intensity: Intensity
    var bodyFatPercentageText: String // optional, text field

    static func fromProfile(_ p: UserProfileDTO) -> UserProfileDraft {
        return UserProfileDraft(
            name: p.name,
            sex: p.sex,
            dateOfBirth: DateFormatters.apiDate.date(from: p.dateOfBirth) ?? .now,
            weightKgText: Self.formatNumber(p.weightKg),
            heightCmText: Self.formatNumber(p.heightCm),
            activityLevel: p.activityLevel,
            goal: p.goal,
            intensity: p.intensity,
            bodyFatPercentageText: p.bodyFatPercentage.map(Self.formatNumber) ?? ""
        )
    }
    
    
    private static func formatNumber(_ x: Double) -> String {
        let s = String(format: "%.2f", x)
        return s
    }
}

struct FoodLogDraft: Equatable, Sendable {

    var id: Int64
    var usdaId: Int64?
    var name: String
    var brand: String?
    var servingSize: Double
    var servingUnit: String

    var calories: Int
    var proteinG: Int
    var carbsG: Int
    var fatG: Int

    static func fromFoodLog(_ f: FoodLogDTO) -> FoodLogDraft {
        FoodLogDraft(
            id: f.id,
            usdaId: f.usdaId,
            name: f.name,
            brand: f.brand,
            servingSize: f.servingSize,
            servingUnit: f.servingUnit,
            calories: f.calories,
            proteinG: f.proteinG,
            carbsG: f.carbsG,
            fatG: f.fatG
        )
    }
}

extension FoodLogDraft {

    var servingSizeText: String {
        get { String(format: "%.2f", servingSize) }
        set {
            let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)

            if let v = Double(trimmed), v > 0 {
                servingSize = v
            }
        }
    }
}
