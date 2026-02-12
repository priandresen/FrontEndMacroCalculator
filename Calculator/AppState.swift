//
//  AppState.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import Foundation
import Combine

@MainActor
final class AppState: ObservableObject {
    
    @Published private(set) var userId: Int64?
    @Published private(set) var userProfile: UserProfileDTO?
    @Published private(set) var activeMacros: MacroGoalDTO?
    @Published private(set) var dailyLog: DailyLogDTO?
    
    @Published var selectedLogDate: Date = Calendar.current.startOfDay(for: Date())
    
    @Published private(set) var foodSearchResults: [FoodSearchResultDTO] = []
    @Published private(set) var isSearchingFood: Bool = false
    
    @Published private(set) var selectedFoodDetails: FoodDetailsDTO?
    @Published private(set) var isLoadingFoodDetails: Bool = false
    
    @Published var isLoading: Bool = false
    @Published var alertMessage: String?
    
    private let api: APIClient
    
    init(api: APIClient = APIClient()) {
        self.api = api
    }
    
    // Session
    
    func logOff() {
        userId = nil
        userProfile = nil
        activeMacros = nil
        dailyLog = nil
    }
    
    // refresh
    
    func refreshFromServer() async {
        guard let userId else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            async let profileTask = api.getUserProfile(id: userId)
            async let macrosTask  = api.getActiveMacros(id: userId)
            async let dailyLogTask = api.getDailyLog(userId: userId, date: selectedLogDate)
            
            let (p, m, d) = try await (profileTask, macrosTask, dailyLogTask)
            
            userProfile = p
            activeMacros = m
            dailyLog = d
        } catch {
            alertMessage = error.localizedDescription
        }
    }
    
    // Login
    
    func login(withUserId id: Int64) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Validate ID by fetching profile
            let profile = try await api.getUserProfile(id: id)
            userId = id
            //            userProfile = profile
            
            await refreshFromServer()
            return userProfile != nil
        } catch {
            alertMessage = error.localizedDescription
            return false
        }
    }
    
    // MARK: - Create
    
    func createNewUser(_ payload: CreateUserProfileDTO) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Decode id from the POST response
            let created = try await api.createUserProfileReturningId(payload)
            userId = created.userProfile.id
            
            //get request
            await refreshFromServer()
            return true
        } catch {
            alertMessage = error.localizedDescription
            return false
        }
    }
    
    
    // MARK: - Patch
    
    func patchUser(using draft: UserProfileDraft) async {
        guard let userId, let current = userProfile else { return }
        
        let patch = PatchBuilder.buildPatch(current: current, draft: draft)
        if patch.isEmpty {
            alertMessage = "No changes to save."
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await api.patchUserProfile(id: userId, payload: patch.payload)
            await refreshFromServer()
        } catch {
            alertMessage = error.localizedDescription
        }
    }
    
    func patchFoodLog(using draft: FoodLogDraft) async {
        guard let userId else {
            alertMessage = "Missing user id."
            return
        }
        guard let log = dailyLog, let dailyLogId = log.id else {
            alertMessage = "Missing daily log id."
            return
        }

        // Find the “current” FoodLogDTO in the selected day (source of truth)
        guard let current = log.foodLogs.first(where: { $0.id == draft.id }) else {
            alertMessage = "Food log not found in selected day."
            return
        }

        let patch = FoodPatchBuilder.buildPatch(current: current, draft: draft)
        if patch.isEmpty {
            alertMessage = "No changes to save."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            try await api.patchFoodLog(
                userId: userId,
                dailyLogId: dailyLogId,
                foodLogId: draft.id,
                payload: patch.payload
            )

            // Source of truth: refetch the day
            dailyLog = try await api.getDailyLog(userId: userId, date: selectedLogDate)
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    
    // Search food
    
    func searchFoods(query: String) async {
        isSearchingFood = true
        defer { isSearchingFood = false }
        
        do {
            foodSearchResults = try await api.searchFoods(query: query)
        } catch {
            alertMessage = error.localizedDescription
            foodSearchResults = []
        }
    }
    
    func loadFoodDetails(fdcId: Int64) async {
        isLoadingFoodDetails = true
        defer { isLoadingFoodDetails = false }

        do {
            selectedFoodDetails = try await api.getFoodDetails(fdcId: fdcId)
        } catch {
            alertMessage = error.localizedDescription
            selectedFoodDetails = nil
        }
    }

    func addFoodToTodayLog(fdcId: Int64, servingSize: Double) async -> Bool {
        guard let userId else {
            alertMessage = "Missing user id."
            return false
        }
        guard servingSize > 0 else {
            alertMessage = "Serving size must be greater than 0."
            return false
        }

        isLoading = true
        defer { isLoading = false }

        do {
            try await api.addFoodToDailyLog(
                userId: userId,
                date: selectedLogDate,
                fdcId: fdcId,
                servingSize: servingSize
            )
            await refreshFromServer()
//            dailyLog = updated
            return true
        } catch {
            alertMessage = error.localizedDescription
            return false
        }
    }
    
    
    func loadDailyLog(for date: Date) async {
            guard let userId else {
                alertMessage = "Missing user id."
                return
            }

            isLoading = true
            defer { isLoading = false }

            do {
                dailyLog = try await api.getDailyLog(userId: userId, date: date)
            } catch {
                alertMessage = error.localizedDescription
                dailyLog = nil
            }
        }

        func goToPreviousDay() async {
            selectedLogDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedLogDate) ?? selectedLogDate
            await loadDailyLog(for: selectedLogDate)
        }

        func goToNextDay() async {
            selectedLogDate = Calendar.current.date(byAdding: .day, value: 1, to: selectedLogDate) ?? selectedLogDate
            await loadDailyLog(for: selectedLogDate)
        }

        func deleteFoodFromSelectedDay(foodLogId: Int64) async {
            guard let userId else {
                alertMessage = "Missing user id."
                return
            }
            guard let log = dailyLog, let dailyLogId = log.id else {
                alertMessage = "Missing daily log id."
                return
            }

            isLoading = true
            defer { isLoading = false }

            do {
                try await api.deleteFoodLog(userId: userId, dailyLogId: dailyLogId, foodLogId: foodLogId)
                
                dailyLog = try await api.getDailyLog(userId: userId, date: selectedLogDate)
            } catch {
                alertMessage = error.localizedDescription
            }
        }
    
    
    
    

}
// MARK: - Patch builder

private enum FoodPatchBuilder {
    struct PatchResult {
        let payload: UpdateFoodLogDTO
        let isEmpty: Bool
    }

    static func buildPatch(current: FoodLogDTO, draft: FoodLogDraft) -> PatchResult {
        var payload = UpdateFoodLogDTO()

        // Only send servingSize if it changed and is valid
        if draft.servingSize > 0, draft.servingSize != current.servingSize {
            payload.servingSize = draft.servingSize
        }

        let empty = (payload.servingSize == nil)
        return PatchResult(payload: payload, isEmpty: empty)
    }
}


private enum PatchBuilder {
    struct PatchResult {
        let payload: UpdateUserProfileDTO
        let isEmpty: Bool
    }

    static func buildPatch(current: UserProfileDTO, draft: UserProfileDraft) -> PatchResult {
        var payload = UpdateUserProfileDTO()

        if draft.name.trimmingCharacters(in: .whitespacesAndNewlines) != current.name {
            payload.name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        if draft.sex != current.sex { payload.sex = draft.sex }

//        if draft.dateOfBirth != current.dateOfBirth { payload.dateOfBirth = draft.dateOfBirth }
        let draftDOBString = DateFormatters.apiDate.string(from: draft.dateOfBirth)
        if draftDOBString != current.dateOfBirth {
            payload.dateOfBirth = draftDOBString
        }

        if let w = Double(draft.weightKgText), w > 0, w != current.weightKg { payload.weightKg = w }

        if let h = Double(draft.heightCmText), h > 0, h != current.heightCm { payload.heightCm = h }

        if draft.activityLevel != current.activityLevel { payload.activityLevel = draft.activityLevel }

        if draft.goal != current.goal { payload.goal = draft.goal }

        if draft.intensity != current.intensity { payload.intensity = draft.intensity }

        // Body fat: allow empty (means "no change")
        let trimmedBF = draft.bodyFatPercentageText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedBF.isEmpty, let bf = Double(trimmedBF), (0.0...1.0).contains(bf) {
            if current.bodyFatPercentage != bf {
                payload.bodyFatPercentage = bf
            }
        }

        let empty =
            payload.name == nil &&
            payload.sex == nil &&
            payload.dateOfBirth == nil &&
            payload.weightKg == nil &&
            payload.heightCm == nil &&
            payload.activityLevel == nil &&
            payload.goal == nil &&
            payload.intensity == nil &&
            payload.bodyFatPercentage == nil

        return PatchResult(payload: payload, isEmpty: empty)
    }
}
