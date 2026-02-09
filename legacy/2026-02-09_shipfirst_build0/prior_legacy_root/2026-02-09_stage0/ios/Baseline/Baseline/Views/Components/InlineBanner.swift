import SwiftUI

struct InlineBanner: View {
    let text: String

    var body: some View {
        Text(text)
            .font(BaselineTheme.Font.small)
            .foregroundColor(BaselineTheme.Color.textSecondary)
            .padding(.horizontal, BaselineTheme.Spacing.m)
            .padding(.vertical, BaselineTheme.Spacing.s)
            .background(BaselineTheme.Color.subtle)
            .cornerRadius(BaselineTheme.Radius.s)
    }
}
