import Foundation
import SwiftUI

@MainActor
final class AppViewModel: ObservableObject {
    enum Screen {
        case welcome
        case checkIn
        case summary
        case guidance
        case preferences
    }

    enum RequestState {
        case idle
        case loading
        case failed(String)
    }

    @Published var screen: Screen = .welcome
    @Published var requestState: RequestState = .idle
    @Published var guidanceResponse: GuidanceResponse?
    @Published var offlineNotice: String?
    @Published var preferences: Preferences = .defaultValue

    let sessionId: String = SessionManager.shared.sessionId

    func loadPreferences() async {
        if let cached = LocalStore.loadPreferences() {
            preferences = cached
        }
        do {
            if let remote = try await APIClient.shared.getPreferences(sessionId: sessionId) {
                preferences = remote
                LocalStore.savePreferences(remote)
            }
        } catch {
            // Silent: keep cached preferences
        }
    }

    func savePreferences(_ newValue: Preferences) async {
        preferences = newValue
        LocalStore.savePreferences(newValue)
        do {
            _ = try await APIClient.shared.savePreferences(sessionId: sessionId, preferences: newValue)
        } catch {
            // Silent: keep local preference even if network fails
        }
    }

    func submitCheckIn(_ checkIn: CheckInAnswers) async {
        requestState = .loading
        offlineNotice = nil

        do {
            let response = try await APIClient.shared.getGuidance(sessionId: sessionId, checkIn: checkIn)
            guidanceResponse = response
            LocalStore.saveGuidance(response)
            requestState = .idle
            screen = .summary
        } catch {
            if let cached = LocalStore.loadGuidance() {
                guidanceResponse = cached
                offlineNotice = "Using your last saved guidance."
                requestState = .idle
                screen = .summary
            } else {
                let fallback = GuidanceResponse.fallback(from: checkIn)
                guidanceResponse = fallback
                offlineNotice = "Working from your check-in."
                requestState = .idle
                screen = .summary
            }
        }
    }
}
