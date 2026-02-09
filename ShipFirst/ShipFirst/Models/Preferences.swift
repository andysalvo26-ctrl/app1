import Foundation

struct Preferences: Codable {
    var time_of_day: String
    var constraint: String
    var reminders: Bool

    static let defaultValue = Preferences(time_of_day: "Any", constraint: "low effort", reminders: false)
}
