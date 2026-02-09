import Foundation

enum LocalStore {
    private static let guidanceKey = "baseline.guidance_cache"
    private static let preferencesKey = "baseline.preferences"

    static func saveGuidance(_ response: GuidanceResponse) {
        let cache = GuidanceCache(response: response, savedAt: Date())
        if let data = try? JSONEncoder().encode(cache) {
            UserDefaults.standard.setValue(data, forKey: guidanceKey)
        }
    }

    static func loadGuidance() -> GuidanceResponse? {
        guard let data = UserDefaults.standard.data(forKey: guidanceKey) else { return nil }
        if let cache = try? JSONDecoder().decode(GuidanceCache.self, from: data) {
            return cache.response
        }
        return nil
    }

    static func savePreferences(_ preferences: Preferences) {
        if let data = try? JSONEncoder().encode(preferences) {
            UserDefaults.standard.setValue(data, forKey: preferencesKey)
        }
    }

    static func loadPreferences() -> Preferences? {
        guard let data = UserDefaults.standard.data(forKey: preferencesKey) else { return nil }
        return try? JSONDecoder().decode(Preferences.self, from: data)
    }
}

struct GuidanceCache: Codable {
    let response: GuidanceResponse
    let savedAt: Date
}
