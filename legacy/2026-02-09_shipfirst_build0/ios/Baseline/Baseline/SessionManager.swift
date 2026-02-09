import Foundation

final class SessionManager {
    static let shared = SessionManager()
    private let key = "baseline.session_id"

    private(set) var sessionId: String

    private init() {
        if let existing = UserDefaults.standard.string(forKey: key) {
            sessionId = existing
        } else {
            let newId = UUID().uuidString
            UserDefaults.standard.setValue(newId, forKey: key)
            sessionId = newId
        }
    }
}
