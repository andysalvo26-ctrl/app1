import SwiftUI

enum BaselineTheme {
    enum Spacing {
        static let xs: CGFloat = 6
        static let s: CGFloat = 10
        static let m: CGFloat = 16
        static let l: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    enum Radius {
        static let s: CGFloat = 10
        static let m: CGFloat = 14
        static let l: CGFloat = 20
    }

    enum Color {
        static let background = SwiftUI.Color(red: 0.97, green: 0.96, blue: 0.94)
        static let surface = SwiftUI.Color(red: 1.00, green: 0.99, blue: 0.98)
        static let textPrimary = SwiftUI.Color(red: 0.14, green: 0.13, blue: 0.12)
        static let textSecondary = SwiftUI.Color(red: 0.46, green: 0.44, blue: 0.42)
        static let accent = SwiftUI.Color(red: 0.24, green: 0.36, blue: 0.30)
        static let border = SwiftUI.Color(red: 0.88, green: 0.86, blue: 0.84)
        static let subtle = SwiftUI.Color(red: 0.92, green: 0.90, blue: 0.88)
    }

    enum Font {
        static let title = SwiftUI.Font.system(size: 28, weight: .semibold, design: .serif)
        static let body = SwiftUI.Font.system(size: 16, weight: .regular, design: .rounded)
        static let bodyEmphasis = SwiftUI.Font.system(size: 16, weight: .medium, design: .rounded)
        static let small = SwiftUI.Font.system(size: 13, weight: .regular, design: .rounded)
    }
}
