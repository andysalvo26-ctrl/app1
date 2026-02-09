import Foundation

final class APIClient {
    static let shared = APIClient()
    private init() {}

    private func makeRequest(path: String, method: String, body: Data?) throws -> URLRequest {
        let url = AppConfig.functionsBaseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(AppConfig.supabaseAnonKey)", forHTTPHeaderField: "Authorization")
        request.setValue(AppConfig.supabaseAnonKey, forHTTPHeaderField: "apikey")
        request.httpBody = body
        return request
    }

    func getGuidance(sessionId: String, checkIn: CheckInAnswers) async throws -> GuidanceResponse {
        var payload = checkIn
        payload.user_note = checkIn.user_note?.trimmingCharacters(in: .whitespacesAndNewlines)

        let requestPayload = GuidanceRequest(session_id: sessionId, checkin: payload)
        let body = try JSONEncoder().encode(requestPayload)

        let request = try makeRequest(path: "get_guidance", method: "POST", body: body)
        let (data, response) = try await URLSession.shared.data(for: request)
        try validate(response)
        return try JSONDecoder().decode(GuidanceResponse.self, from: data)
    }

    func savePreferences(sessionId: String, preferences: Preferences) async throws -> Preferences {
        let body = try JSONEncoder().encode(PreferencesRequest(session_id: sessionId, preferences: preferences))
        let request = try makeRequest(path: "save_preferences", method: "POST", body: body)
        let (data, response) = try await URLSession.shared.data(for: request)
        try validate(response)
        return try JSONDecoder().decode(Preferences.self, from: data)
    }

    func getPreferences(sessionId: String) async throws -> Preferences? {
        let body = try JSONEncoder().encode(SessionRequest(session_id: sessionId))
        let request = try makeRequest(path: "get_preferences", method: "POST", body: body)
        let (data, response) = try await URLSession.shared.data(for: request)
        try validate(response)
        if data.isEmpty { return nil }
        return try JSONDecoder().decode(Preferences.self, from: data)
    }

    private func validate(_ response: URLResponse) throws {
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
    }
}

private struct GuidanceRequest: Codable {
    let session_id: String
    let checkin: CheckInAnswers
}

private struct PreferencesRequest: Codable {
    let session_id: String
    let preferences: Preferences
}

private struct SessionRequest: Codable {
    let session_id: String
}
