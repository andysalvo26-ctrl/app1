import SwiftUI

struct GuidanceView: View {
    @EnvironmentObject private var appModel: AppViewModel
    @State private var showTimer = false

    var body: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.l) {
            HStack {
                Text("Next steps")
                    .font(BaselineTheme.Font.title)
                    .foregroundColor(BaselineTheme.Color.textPrimary)
                Spacer()
                Button("Preferences") {
                    withAnimation { appModel.screen = .preferences }
                }
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.textSecondary)
            }

            if let guidance = appModel.guidanceResponse {
                ForEach(guidance.guidance) { item in
                    GuidanceCard(item: item, onDoNow: {
                        showTimer = true
                    })
                }
            }

            Text("If you want clinical support, reach out to a professional.")
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.textSecondary)

            Spacer()
        }
        .padding(BaselineTheme.Spacing.xl)
        .sheet(isPresented: $showTimer) {
            SimpleTimerSheet()
        }
        .overlay(alignment: .top) {
            if let notice = appModel.offlineNotice {
                InlineBanner(text: notice)
                    .padding(.top, BaselineTheme.Spacing.m)
            }
        }
    }
}
