import SwiftUI

struct OptionRow: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(BaselineTheme.Font.body)
                    .foregroundColor(BaselineTheme.Color.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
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
}
