import SwiftUI

struct SummaryView: View {
    @EnvironmentObject private var appModel: AppViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.l) {
            Spacer()

            if let guidance = appModel.guidanceResponse {
                ForEach(guidance.state_summary, id: \.self) { line in
                    Text(line)
                        .font(BaselineTheme.Font.title)
                        .foregroundColor(BaselineTheme.Color.textPrimary)
                }
            }

            Text("This is not medical advice.")
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.textSecondary)

            Spacer()

            PrimaryButton(title: "Show next steps") {
                withAnimation { appModel.screen = .guidance }
            }
        }
        .padding(BaselineTheme.Spacing.xl)
        .overlay(alignment: .top) {
            if let notice = appModel.offlineNotice {
                InlineBanner(text: notice)
                    .padding(.top, BaselineTheme.Spacing.m)
            }
        }
    }
}
