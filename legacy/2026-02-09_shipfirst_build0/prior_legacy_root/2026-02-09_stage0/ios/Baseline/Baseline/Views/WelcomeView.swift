import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject private var appModel: AppViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.l) {
            Spacer()

            Text("How are you today?")
                .font(BaselineTheme.Font.title)
                .foregroundColor(BaselineTheme.Color.textPrimary)

            Text("A short check-in for simple, practical guidance.")
                .font(BaselineTheme.Font.body)
                .foregroundColor(BaselineTheme.Color.textSecondary)

            Spacer()

            PrimaryButton(title: "Start") {
                withAnimation { appModel.screen = .checkIn }
            }
        }
        .padding(BaselineTheme.Spacing.xl)
    }
}
