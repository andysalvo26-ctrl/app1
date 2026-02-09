import SwiftUI

struct GuidanceCard: View {
    let item: GuidanceItem
    let onDoNow: () -> Void
    @State private var saved = false

    var body: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.s) {
            Text("You could try")
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.textSecondary)

            Text(item.text)
                .font(BaselineTheme.Font.body)
                .foregroundColor(BaselineTheme.Color.textPrimary)

            HStack(spacing: BaselineTheme.Spacing.m) {
                Button("Do now") { onDoNow() }
                    .font(BaselineTheme.Font.small)
                    .foregroundColor(BaselineTheme.Color.accent)
                Button(saved ? "Saved" : "Save for later") {
                    withAnimation(.easeInOut(duration: 0.2)) { saved.toggle() }
                }
                .font(BaselineTheme.Font.small)
                .foregroundColor(saved ? BaselineTheme.Color.accent : BaselineTheme.Color.textSecondary)
            }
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
