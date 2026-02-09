import SwiftUI

struct SummaryView: View {
    @EnvironmentObject private var appModel: AppViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BaselineTheme.Spacing.l) {
                Text("Builder Package Ledger")
                    .font(BaselineTheme.Font.title)
                    .foregroundColor(BaselineTheme.Color.textPrimary)

                Text("Will Build")
                    .font(BaselineTheme.Font.bodyEmphasis)
                ledgerList(appModel.package.mustHaves.map(\.text), emptyText: "No must-haves yet")

                Text("Will Not Build")
                    .font(BaselineTheme.Font.bodyEmphasis)
                ledgerList(appModel.package.exclusions.map(\.text), emptyText: "No exclusions yet")

                Text("Blocked")
                    .font(BaselineTheme.Font.bodyEmphasis)
                ledgerList(openBlockers, emptyText: "No open blockers")

                VStack(alignment: .leading, spacing: BaselineTheme.Spacing.s) {
                    Text("Lock readiness")
                        .font(BaselineTheme.Font.bodyEmphasis)
                    Text(appModel.lockResult.isPass ? "PASS" : "FAIL")
                        .font(BaselineTheme.Font.title)
                        .foregroundColor(appModel.lockResult.isPass ? BaselineTheme.Color.accent : .red)
                    Text("\(passedCount)/\(appModel.lockResult.checks.count) checks passing")
                        .font(BaselineTheme.Font.small)
                        .foregroundColor(BaselineTheme.Color.textSecondary)
                }
                .padding(BaselineTheme.Spacing.m)
                .background(BaselineTheme.Color.surface)
                .cornerRadius(BaselineTheme.Radius.m)

                PrimaryButton(title: "Evidence Rail + Assumptions") {
                    withAnimation { appModel.screen = .guidance }
                }

                PrimaryButton(title: "LockGate") {
                    appModel.runLockGate()
                    withAnimation { appModel.screen = .preferences }
                }

                Button("Back to inputs") {
                    withAnimation { appModel.screen = .checkIn }
                }
                .font(BaselineTheme.Font.body)
                .foregroundColor(BaselineTheme.Color.textSecondary)
            }
            .padding(BaselineTheme.Spacing.xl)
        }
        .onAppear {
            appModel.runLockGate()
        }
    }

    private var openBlockers: [String] {
        appModel.package.blockers
            .filter { $0.status == .open || $0.status == .deferredBlocking }
            .map { "\($0.question) [\($0.status.rawValue)]" }
    }

    private var passedCount: Int {
        appModel.lockResult.checks.filter { $0.passed }.count
    }

    @ViewBuilder
    private func ledgerList(_ items: [String], emptyText: String) -> some View {
        if items.isEmpty {
            Text(emptyText)
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.textSecondary)
        } else {
            VStack(alignment: .leading, spacing: BaselineTheme.Spacing.s) {
                ForEach(items, id: \.self) { item in
                    Text("• \(item)")
                        .font(BaselineTheme.Font.body)
                        .foregroundColor(BaselineTheme.Color.textPrimary)
                }
            }
        }
    }
}
