import SwiftUI

struct LoadingRow: View {
    let text: String

    var body: some View {
        HStack(spacing: BaselineTheme.Spacing.s) {
            ProgressView()
            Text(text)
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.textSecondary)
        }
        .padding(.top, BaselineTheme.Spacing.s)
    }
}
