import SwiftUI

struct GuidanceCard: View {
    let title: String
    let bodyText: String

    var body: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.s) {
            Text(title)
                .font(BaselineTheme.Font.bodyEmphasis)
                .foregroundColor(BaselineTheme.Color.textPrimary)
            Text(bodyText)
                .font(BaselineTheme.Font.body)
                .foregroundColor(BaselineTheme.Color.textSecondary)
        }
        .padding(BaselineTheme.Spacing.m)
        .background(BaselineTheme.Color.surface)
        .cornerRadius(BaselineTheme.Radius.m)
        .overlay(
            RoundedRectangle(cornerRadius: BaselineTheme.Radius.m)
                .stroke(BaselineTheme.Color.border, lineWidth: 1)
        )
    }
}
