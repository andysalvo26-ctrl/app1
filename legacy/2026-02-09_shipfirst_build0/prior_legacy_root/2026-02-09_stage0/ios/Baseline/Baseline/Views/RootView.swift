import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appModel: AppViewModel

    var body: some View {
        ZStack {
            BaselineTheme.Color.background
                .ignoresSafeArea()

            content
                .transition(.opacity.combined(with: .move(edge: .bottom)))
                .animation(.easeInOut(duration: 0.2), value: appModel.screen)
        }
        .task {
            await appModel.loadPreferences()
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
