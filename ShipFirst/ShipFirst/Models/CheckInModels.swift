import Foundation

enum FoundryChapter: Int, CaseIterable, Identifiable {
    case identity
    case scope
    case architecture
    case validation
    case finalization

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .identity: return "1. Identity"
        case .scope: return "2. Scope"
        case .architecture: return "3. Architecture"
        case .validation: return "4. Validation"
        case .finalization: return "5. Finalize"
        }
    }
}

enum InputParsing {
    static func csvToList(_ input: String) -> [String] {
        input
            .split(separator: ",")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    static func lineBreakToList(_ input: String) -> [String] {
        input
            .split(separator: "\n")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}
