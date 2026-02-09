import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject private var appModel: AppViewModel

    @State private var mode: BuildMode = .creative
    @State private var platform: AppPlatform = .iOS
    @State private var appName = ""
    @State private var companyName = ""
    @State private var decisionOwner = ""
    @State private var logoChoice: LogoChoice = .placeholder

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BaselineTheme.Spacing.l) {
                Text("ShipFirst")
                    .font(BaselineTheme.Font.title)
                    .foregroundColor(BaselineTheme.Color.textPrimary)

                Text("Turn raw creativity into a lockable build package. Start fast, lock safely.")
                    .font(BaselineTheme.Font.body)
                    .foregroundColor(BaselineTheme.Color.textSecondary)

                section("Mode") {
                    Picker("Mode", selection: $mode) {
                        ForEach(BuildMode.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                section("Platform") {
                    Picker("Platform", selection: $platform) {
                        ForEach(AppPlatform.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                section("Project identity") {
                    TextField("App name", text: $appName)
                        .textFieldStyle(.roundedBorder)
                    TextField("Company name", text: $companyName)
                        .textFieldStyle(.roundedBorder)
                    TextField("Decision owner", text: $decisionOwner)
                        .textFieldStyle(.roundedBorder)
                    Picker("Logo", selection: $logoChoice) {
                        ForEach(LogoChoice.allCases) { choice in
                            Text(choice.rawValue).tag(choice)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                PrimaryButton(title: "Start package") {
                    applyToPackage()
                    appModel.moveToCheckIn()
                }

                Button("Load Foundry demo package") {
                    appModel.loadDemo(mode: .foundry)
                }
                .font(BaselineTheme.Font.body)
                .foregroundColor(BaselineTheme.Color.accent)
            }
            .padding(BaselineTheme.Spacing.xl)
        }
        .onAppear {
            let package = appModel.package
            mode = package.mode
            platform = package.platform ?? .iOS
            appName = package.appName
            companyName = package.companyName
            decisionOwner = package.decisionOwner
            logoChoice = package.logoChoice
        }
    }

    private func applyToPackage() {
        appModel.package.mode = mode
        appModel.package.platform = platform
        appModel.package.appName = appName.trimmingCharacters(in: .whitespacesAndNewlines)
        appModel.package.companyName = companyName.trimmingCharacters(in: .whitespacesAndNewlines)
        appModel.package.decisionOwner = decisionOwner.trimmingCharacters(in: .whitespacesAndNewlines)
        appModel.package.logoChoice = logoChoice
        appModel.save(sourceRef: "welcome_identity")
    }

    @ViewBuilder
    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.s) {
            Text(title)
                .font(BaselineTheme.Font.bodyEmphasis)
                .foregroundColor(BaselineTheme.Color.textPrimary)
            content()
        }
    }
}
