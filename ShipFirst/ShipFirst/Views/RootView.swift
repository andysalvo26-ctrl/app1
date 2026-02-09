import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appModel: AppViewModel

    var body: some View {
        ZStack {
            BaselineTheme.Color.background
                .ignoresSafeArea()

            content
                .animation(.easeInOut(duration: 0.2), value: appModel.screen)
        }
        .overlay(alignment: .top) {
            if let notice = appModel.notice {
                InlineBanner(text: notice)
                    .padding(.horizontal, BaselineTheme.Spacing.m)
                    .padding(.top, BaselineTheme.Spacing.m)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch appModel.screen {
        case .welcome:
            WelcomeView()
        case .checkIn:
            CheckInView()
        case .summary:
            SummaryView()
        case .guidance:
            GuidanceView()
        case .preferences:
            PreferencesView()
        }
    }
}
