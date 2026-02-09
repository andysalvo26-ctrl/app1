import Foundation

struct CheckInAnswers: Codable {
    var energy_level: String = ""
    var mood_stability: String = ""
    var pressure_level: String = ""
    var focus_clarity: String = ""
    var social_connection: String = ""
    var sleep_quality: String = ""
    var user_note: String? = nil
}

struct CheckInOption: Identifiable {
    let id = UUID()
    let label: String
    let value: String
}

struct CheckInQuestion: Identifiable {
    let id = UUID()
    let prompt: String
    let options: [CheckInOption]
    let keyPath: WritableKeyPath<CheckInAnswers, String>
}
