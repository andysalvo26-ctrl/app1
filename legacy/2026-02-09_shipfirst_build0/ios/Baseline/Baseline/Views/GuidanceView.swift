import SwiftUI

struct GuidanceView: View {
    @EnvironmentObject private var appModel: AppViewModel

    @State private var assumptionText = ""
    @State private var assumptionImpact: AssumptionImpact = .high
    @State private var assumptionTouchesLock = true

    @State private var blockerQuestion = ""
    @State private var blockerOwner = ""
    @State private var blockerTouch: BlockerTouch = .mustHave
    @State private var blockerStatus: BlockerStatus = .open
    @State private var blockerMovedOut = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BaselineTheme.Spacing.l) {
                Text("Evidence Rail")
                    .font(BaselineTheme.Font.title)
                    .foregroundColor(BaselineTheme.Color.textPrimary)

                Text("Each requirement must show where it came from.")
                    .font(BaselineTheme.Font.small)
                    .foregroundColor(BaselineTheme.Color.textSecondary)

                evidenceSection
                assumptionsSection
                blockersSection

                PrimaryButton(title: "Run LockGate") {
                    appModel.runLockGate()
                    withAnimation { appModel.screen = .preferences }
                }

                Button("Back to review") {
                    withAnimation { appModel.screen = .summary }
                }
                .font(BaselineTheme.Font.body)
                .foregroundColor(BaselineTheme.Color.textSecondary)
            }
            .padding(BaselineTheme.Spacing.xl)
        }
    }

    private var evidenceSection: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.s) {
            Text("Provenance ledger")
                .font(BaselineTheme.Font.bodyEmphasis)

            if appModel.package.provenance.isEmpty {
                Text("No evidence entries yet.")
                    .font(BaselineTheme.Font.small)
                    .foregroundColor(BaselineTheme.Color.textSecondary)
            } else {
                ForEach(appModel.package.provenance.sorted(by: { $0.updatedAt > $1.updatedAt })) { record in
                    HStack(alignment: .top, spacing: BaselineTheme.Spacing.s) {
                        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.xs) {
                            Text(record.label)
                                .font(BaselineTheme.Font.body)
                            Text(record.sourceRef)
                                .font(BaselineTheme.Font.small)
                                .foregroundColor(BaselineTheme.Color.textSecondary)
                        }
                        Spacer()
                        Text(record.sourceType.rawValue)
                            .font(BaselineTheme.Font.small)
                            .padding(.horizontal, BaselineTheme.Spacing.s)
                            .padding(.vertical, 4)
                            .background(BaselineTheme.Color.subtle)
                            .cornerRadius(BaselineTheme.Radius.s)
                    }
                    .padding(BaselineTheme.Spacing.s)
                    .background(BaselineTheme.Color.surface)
                    .cornerRadius(BaselineTheme.Radius.s)
                }
            }
        }
    }

    private var assumptionsSection: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.s) {
            Text("Assumptions")
                .font(BaselineTheme.Font.bodyEmphasis)

            TextField("Assumption statement", text: $assumptionText)
                .textFieldStyle(.roundedBorder)

            Picker("Impact", selection: $assumptionImpact) {
                ForEach(AssumptionImpact.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.segmented)

            Toggle("Touches lock-critical scope", isOn: $assumptionTouchesLock)

            Button("Add assumption") {
                appModel.addAssumption(
                    statement: assumptionText,
                    impact: assumptionImpact,
                    touchesLockCritical: assumptionTouchesLock
                )
                assumptionText = ""
            }
            .font(BaselineTheme.Font.small)
            .foregroundColor(BaselineTheme.Color.accent)

            ForEach(appModel.package.assumptions) { assumption in
                VStack(alignment: .leading, spacing: BaselineTheme.Spacing.xs) {
                    Text(assumption.statement)
                        .font(BaselineTheme.Font.body)

                    Picker("Approval", selection: Binding(
                        get: { assumption.approvalStatus },
                        set: { appModel.updateAssumptionStatus(id: assumption.id, status: $0) }
                    )) {
                        ForEach(AssumptionApprovalStatus.allCases) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding(BaselineTheme.Spacing.s)
                .background(BaselineTheme.Color.surface)
                .cornerRadius(BaselineTheme.Radius.s)
            }
        }
    }

    private var blockersSection: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.s) {
            Text("Blockers")
                .font(BaselineTheme.Font.bodyEmphasis)

            TextField("Blocker question", text: $blockerQuestion)
                .textFieldStyle(.roundedBorder)
            TextField("Owner", text: $blockerOwner)
                .textFieldStyle(.roundedBorder)

            Picker("Touches", selection: $blockerTouch) {
                ForEach(BlockerTouch.allCases) { touch in
                    Text(touch.rawValue).tag(touch)
                }
            }
            .pickerStyle(.menu)

            Picker("Status", selection: $blockerStatus) {
                ForEach(BlockerStatus.allCases) { status in
                    Text(status.rawValue).tag(status)
                }
            }
            .pickerStyle(.menu)

            Toggle("Blocked scope moved out of Will Build", isOn: $blockerMovedOut)

            Button("Add blocker") {
                appModel.addBlocker(
                    question: blockerQuestion,
                    touch: blockerTouch,
                    owner: blockerOwner,
                    status: blockerStatus,
                    movedOutOfWillBuild: blockerMovedOut
                )
                blockerQuestion = ""
                blockerOwner = ""
                blockerTouch = .mustHave
                blockerStatus = .open
                blockerMovedOut = false
            }
            .font(BaselineTheme.Font.small)
            .foregroundColor(BaselineTheme.Color.accent)

            ForEach(appModel.package.blockers) { blocker in
                VStack(alignment: .leading, spacing: BaselineTheme.Spacing.xs) {
                    Text(blocker.question)
                        .font(BaselineTheme.Font.body)
                    Text("Owner: \(blocker.owner)")
                        .font(BaselineTheme.Font.small)
                        .foregroundColor(BaselineTheme.Color.textSecondary)

                    Picker("Status", selection: Binding(
                        get: { blocker.status },
                        set: { appModel.updateBlockerStatus(id: blocker.id, status: $0) }
                    )) {
                        ForEach(BlockerStatus.allCases) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle("Moved out of Will Build", isOn: Binding(
                        get: { blocker.blockedScopeMovedOutOfWillBuild },
                        set: { appModel.updateBlockerMovedOut(id: blocker.id, movedOut: $0) }
                    ))

                    Button("Remove") {
                        appModel.removeBlocker(id: blocker.id)
                    }
                    .font(BaselineTheme.Font.small)
                    .foregroundColor(.red)
                }
                .padding(BaselineTheme.Spacing.s)
                .background(BaselineTheme.Color.surface)
                .cornerRadius(BaselineTheme.Radius.s)
            }
        }
    }
}
