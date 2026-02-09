import SwiftUI

struct PreferencesView: View {
    @EnvironmentObject private var appModel: AppViewModel

    @State private var finalConfirm: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BaselineTheme.Spacing.l) {
                Text("LockGate")
                    .font(BaselineTheme.Font.title)
                    .foregroundColor(BaselineTheme.Color.textPrimary)

                Text(appModel.lockResult.isPass ? "PASS" : "FAIL")
                    .font(BaselineTheme.Font.title)
                    .foregroundColor(appModel.lockResult.isPass ? BaselineTheme.Color.accent : .red)

                ForEach(appModel.lockResult.checks) { check in
                    HStack(alignment: .top, spacing: BaselineTheme.Spacing.s) {
                        Image(systemName: check.passed ? "checkmark.circle.fill" : "xmark.octagon.fill")
                            .foregroundColor(check.passed ? BaselineTheme.Color.accent : .red)

                        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.xs) {
                            Text("\(check.number). \(check.title)")
                                .font(BaselineTheme.Font.bodyEmphasis)
                                .foregroundColor(BaselineTheme.Color.textPrimary)
                            if !check.passed {
                                Text(check.detail)
                                    .font(BaselineTheme.Font.small)
                                    .foregroundColor(BaselineTheme.Color.textSecondary)
                            }
                        }
                    }
                    .padding(BaselineTheme.Spacing.s)
                    .background(BaselineTheme.Color.surface)
                    .cornerRadius(BaselineTheme.Radius.s)
                }

                Toggle("I confirm scope, core flows, required integrations, acceptance checks, and blocker status are locked.", isOn: $finalConfirm)
                    .onChange(of: finalConfirm) { newValue in
                        appModel.package.finalLockConfirmation = newValue
                        appModel.save(sourceRef: "final_confirmation")
                    }

                PrimaryButton(title: "Run LockGate") {
                    appModel.runLockGate()
                }

                PrimaryButton(title: "Lock package") {
                    _ = appModel.attemptLock()
                }

                if appModel.package.status == .locked {
                    Text("Package is locked and ready for build.")
                        .font(BaselineTheme.Font.body)
                        .foregroundColor(BaselineTheme.Color.accent)
                }

                Button("Back to review") {
                    withAnimation { appModel.screen = .summary }
                }
                .font(BaselineTheme.Font.body)
                .foregroundColor(BaselineTheme.Color.textSecondary)
            }
            .padding(BaselineTheme.Spacing.xl)
        }
        .onAppear {
            appModel.runLockGate()
            finalConfirm = appModel.package.finalLockConfirmation
        }
    }
}
