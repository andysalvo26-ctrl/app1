import Foundation

struct GuidanceItem: Codable, Identifiable {
    let id: String
    let text: String
    let category: String
    let tip: String?
}

struct GuidanceResponse: Codable {
    let snapshot_version: String
    let state_summary: [String]
    let state_tags: [String]
    let guidance: [GuidanceItem]
    let disclaimer: String

    static func fallback(from checkIn: CheckInAnswers) -> GuidanceResponse {
        let summary = SummaryBuilder.summary(from: checkIn)
        let guidance = [
            GuidanceItem(id: "AR1", text: "Take 60 seconds for a slow breath cycle: inhale 4, exhale 6.", category: "Arousal Regulation", tip: nil),
            GuidanceItem(id: "FR1", text: "Shrink the next task to the first 2 minutes.", category: "Friction Reduction", tip: nil),
            GuidanceItem(id: "RS1", text: "If energy is low, take a short break without screens.", category: "Recovery Support", tip: nil)
        ]
        return GuidanceResponse(
            snapshot_version: "fallback",
            state_summary: summary,
            state_tags: [],
            guidance: guidance,
            disclaimer: "If you want clinical support, reach out to a professional."
        )
    }
}

struct SummaryBuilder {
    static func summary(from checkIn: CheckInAnswers) -> [String] {
        var lines: [String] = []
        switch checkIn.energy_level {
        case "low": lines.append("Low energy today.")
        case "medium": lines.append("Energy feels steady.")
        case "high": lines.append("Energy feels high.")
        default: break
        }

        if checkIn.pressure_level == "high" {
            lines.append("Some pressure present.")
        } else if checkIn.focus_clarity == "scattered" {
            lines.append("Focus looks limited.")
        } else if checkIn.sleep_quality == "poor" {
            lines.append("Recovery looks low today.")
        } else if checkIn.mood_stability == "unsteady" {
            lines.append("Mood feels unsteady.")
        } else if checkIn.mood_stability == "steady" {
            lines.append("Mood feels steady.")
        }

        if lines.isEmpty {
            return ["A quiet check-in today."]
        }
        return Array(lines.prefix(2))
    }
}
