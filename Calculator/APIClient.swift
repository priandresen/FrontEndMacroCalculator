//
//  APIClient.swift
//  Calculator
//
//  Created by Priscilla Andresen on 1/28/26.
//


import Foundation

enum APIError: LocalizedError, Equatable {
    case invalidURL
    case httpStatus(Int, String)
    case decoding(String)
    case encoding(String)
    case network(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL."
        case .httpStatus(let code, let msg):
            return "Server error (\(code)): \(msg)"
        case .decoding(let msg):
            return "Failed to decode response: \(msg)"
        case .encoding(let msg):
            return "Failed to encode request: \(msg)"
        case .network(let msg):
            return "Network error: \(msg)"
        }
    }
}

struct APIClient {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(baseURL: URL = APIConfig.baseURL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session

        let d = JSONDecoder()
        self.decoder = d

        let e = JSONEncoder()
        e.outputFormatting = [.withoutEscapingSlashes]
        self.encoder = e
    }

    // MARK: - Requests

    func getUserProfile(id: Int64) async throws -> UserProfileDTO {
        let url = baseURL.appendingPathComponent("user-profile").appendingPathComponent(String(id))
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        return try await send(req, decodeTo: UserProfileDTO.self)
    }

    func getActiveMacros(id: Int64) async throws -> MacroGoalDTO {
        let url = baseURL
            .appendingPathComponent("user-profile")
            .appendingPathComponent(String(id))
            .appendingPathComponent("macros")
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        return try await send(req, decodeTo: MacroGoalDTO.self)
    }
    
    func getDailyLog(userId: Int64, date: Date) async throws -> DailyLogDTO {
        let dateString = DateFormatters.apiDate.string(from: date)

        let url = baseURL
            .appendingPathComponent("user-profile")
            .appendingPathComponent(String(userId))
            .appendingPathComponent("daily-logs")
            .appendingPathComponent(dateString)

        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        return try await send(req, decodeTo: DailyLogDTO.self)
    }
    
    
    
    
    
    

    func searchFoods(query: String) async throws -> [FoodSearchResultDTO] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw APIError.invalidURL
        }

        components.path = "/api/foods/search"
        components.queryItems = [
            URLQueryItem(name: "query", value: trimmed)
        ]

        guard let url = components.url else {
            throw APIError.invalidURL
        }

        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        return try await send(req, decodeTo: [FoodSearchResultDTO].self)
    }
    
    func getFoodDetails(fdcId: Int64) async throws -> FoodDetailsDTO {
        let url = baseURL
            .appendingPathComponent("api")
            .appendingPathComponent("foods")
            .appendingPathComponent("search")
            .appendingPathComponent(String(fdcId))

        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        return try await send(req, decodeTo: FoodDetailsDTO.self)
    }
    
    func addFoodToDailyLog(userId: Int64, date: Date, fdcId: Int64, servingSize: Double) async throws {
        let dateString = DateFormatters.apiDate.string(from: date)

        let url = baseURL
            .appendingPathComponent("user-profile")
            .appendingPathComponent(String(userId))
            .appendingPathComponent("daily-logs")
            .appendingPathComponent(dateString)
        
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try encode(AddFoodRequestDTO(fdcId: fdcId, servingSize: servingSize))

        try await sendNoContent(req)
    }
    
    func patchFoodLog(
        userId: Int64,
        dailyLogId: Int64,
        foodLogId: Int64,
        payload: UpdateFoodLogDTO
    ) async throws {
        let url = baseURL
            .appendingPathComponent("user-profile")
            .appendingPathComponent(String(userId))
            .appendingPathComponent("daily-logs")
            .appendingPathComponent(String(dailyLogId))
            .appendingPathComponent("foods")
            .appendingPathComponent(String(foodLogId))

        var req = URLRequest(url: url)
        req.httpMethod = "PATCH"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try encode(payload)

        try await sendNoContent(req)
    }

    
    func deleteFoodLog(userId: Int64, dailyLogId: Int64, foodLogId: Int64) async throws {
        let url = baseURL
            .appendingPathComponent("user-profile")
            .appendingPathComponent(String(userId))
            .appendingPathComponent("daily-logs")
            .appendingPathComponent(String(dailyLogId))
            .appendingPathComponent("foods")
            .appendingPathComponent(String(foodLogId))
        
        var req = URLRequest(url: url)
        req.httpMethod = "DELETE"
        
        try await sendNoContent(req)
    }


    func createUserProfile(_ payload: CreateUserProfileDTO) async throws {
        let url = baseURL.appendingPathComponent("user-profile")
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try encode(payload)
        _ = try await send(req, decodeTo: EmptyResponse.self)
    }

    func patchUserProfile(id: Int64, payload: UpdateUserProfileDTO) async throws {
        let url = baseURL.appendingPathComponent("user-profile").appendingPathComponent(String(id))
        var req = URLRequest(url: url)
        req.httpMethod = "PATCH"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try encode(payload)

        try await sendNoContent(req)
    }


    // MARK: - Core send

    private func encode<T: Encodable>(_ value: T) throws -> Data {
        do { return try encoder.encode(value) }
        catch { throw APIError.encoding(String(describing: error)) }
    }

    private func send<T: Decodable>(_ request: URLRequest, decodeTo: T.Type) async throws -> T {
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw APIError.network("Invalid response.")
            }

            // Accept 2xx only
            guard (200...299).contains(http.statusCode) else {
                let msg = Self.bestEffortServerMessage(from: data) ?? HTTPURLResponse.localizedString(forStatusCode: http.statusCode)
                throw APIError.httpStatus(http.statusCode, msg)
            }

            // If caller asked for EmptyResponse, ignore body entirely.
            if T.self == EmptyResponse.self {
                return EmptyResponse() as! T
            }

            do { return try decoder.decode(T.self, from: data) }
            catch { throw APIError.decoding(String(describing: error)) }
        } catch let api as APIError {
            throw api
        } catch {
            throw APIError.network(String(describing: error))
        }
    }
    
    private func sendNoContent(_ request: URLRequest) async throws {
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw APIError.network("Invalid response.")
            }

            
            guard (200...299).contains(http.statusCode) else {
                let msg = Self.bestEffortServerMessage(from: data)
                    ?? HTTPURLResponse.localizedString(forStatusCode: http.statusCode)
                throw APIError.httpStatus(http.statusCode, msg)
            }

            return
        } catch let api as APIError {
            throw api
        } catch {
            throw APIError.network(String(describing: error))
        }
    }

    private static func bestEffortServerMessage(from data: Data) -> String? {
        struct ServerApiError: Decodable { let message: String? }
        if let decoded = try? JSONDecoder().decode(ServerApiError.self, from: data),
           let msg = decoded.message, !msg.isEmpty {
            return msg
        }
        return nil
    }
    
    func createUserProfileReturningId(_ payload: CreateUserProfileDTO) async throws -> CreateUserIdResponseDTO {
        let url = baseURL.appendingPathComponent("user-profile")
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try encode(payload)
        return try await send(req, decodeTo: CreateUserIdResponseDTO.self)
    }



    private struct EmptyResponse: Decodable { init() {} }
}
