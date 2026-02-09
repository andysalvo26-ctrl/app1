import SwiftUI

private enum AcceptanceDraftMode: String, CaseIterable, Identifiable {
    case mustHave = "Must-have"
    case integrationPath = "Integration Path"

    var id: String { rawValue }
}

struct CheckInView: View {
    @EnvironmentObject private var appModel: AppViewModel

    @State private var roleName = ""
    @State private var roleCapabilities = ""

    @State private var primaryOutcome = ""
    @State private var mustHaveText = ""
    @State private var exclusionText = ""

    @State private var flowName = ""
    @State private var flowActorRole = ""
    @State private var flowTrigger = ""
    @State private var flowSteps = ""
    @State private var flowSuccess = ""
    @State private var flowFailure = ""
    @State private var reasonCallsIntegration = false
    @State private var reasonDependsOnData = false
    @State private var reasonWritesSync = false

    @State private var dataObjectName = ""
    @State private var dataObjectFields = ""
    @State private var dataObjectRelationships = ""
    @State private var dataObjectOwnership = ""

    @State private var noIntegrations = false
    @State private var integrationName = ""
    @State private var integrationPurpose = ""
    @State private var integrationDirection: IntegrationDirection = .read
    @State private var integrationCriticality: IntegrationCriticality = .medium

    @State private var timelineConstraint = ""
    @State private var budgetConstraint = ""
    @State private var riskConstraint = ""
    @State private var runtimeAcknowledged = false

    @State private var acceptanceTitle = ""
    @State private var acceptancePass = ""
    @State private var acceptanceFail = ""
    @State private var acceptanceMode: AcceptanceDraftMode = .mustHave
    @State private var selectedMustHaveID = ""
    @State private var selectedFlowID = ""
    @State private var integrationPathType: IntegrationPathType = .integrationHappy

    private let chapterHelp: [FoundryChapter: String] = [
        .identity: "Define ownership, roles, and the core outcome.",
        .scope: "Capture scope boundaries and actor-driven flows.",
        .architecture: "Describe data and integrations in plain language.",
        .validation: "Set constraints and pass/fail acceptance checks.",
        .finalization: "Confirm lock-critical data before ledger review."
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BaselineTheme.Spacing.l) {
                header

                if appModel.package.mode == .foundry {
                    foundryChapterPicker
                }

                if shouldShowIdentity {
                    identitySection
                }
                if shouldShowScope {
                    scopeSection
                }
                if shouldShowArchitecture {
                    architectureSection
                }
                if shouldShowValidation {
                    validationSection
                }

                PrimaryButton(title: "Review package ledger") {
                    syncDraftFieldsToPackage()
                    appModel.moveToSummary()
                }

                Button("Back") {
                    withAnimation { appModel.screen = .welcome }
                }
                .font(BaselineTheme.Font.body)
                .foregroundColor(BaselineTheme.Color.textSecondary)
            }
            .padding(BaselineTheme.Spacing.xl)
        }
        .onAppear(perform: loadDraft)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.s) {
            Text(appModel.package.mode == .creative ? "Creative (Speedrun)" : "Foundry (Deepdive)")
                .font(BaselineTheme.Font.title)
                .foregroundColor(BaselineTheme.Color.textPrimary)

            Text("Every pass must produce lockable constraints, explicit blockers, or testable checks.")
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.textSecondary)
        }
    }

    private var foundryChapterPicker: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.s) {
            Picker("Chapter", selection: $appModel.foundryChapter) {
                ForEach(FoundryChapter.allCases) { chapter in
                    Text(chapter.title).tag(chapter)
                }
            }
            .pickerStyle(.menu)

            Text(chapterHelp[appModel.foundryChapter] ?? "")
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.textSecondary)
        }
    }

    private var shouldShowIdentity: Bool {
        appModel.package.mode == .creative || appModel.foundryChapter == .identity
    }

    private var shouldShowScope: Bool {
        appModel.package.mode == .creative || appModel.foundryChapter == .scope
    }

    private var shouldShowArchitecture: Bool {
        appModel.package.mode == .creative || appModel.foundryChapter == .architecture
    }

    private var shouldShowValidation: Bool {
        appModel.package.mode == .creative || appModel.foundryChapter == .validation || appModel.foundryChapter == .finalization
    }

    private var identitySection: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.m) {
            sectionTitle("Identity + Roles")

            TextField("Primary outcome", text: $primaryOutcome)
                .textFieldStyle(.roundedBorder)

            TextField("Role name", text: $roleName)
                .textFieldStyle(.roundedBorder)
            TextField("Capabilities (comma-separated, verb + object)", text: $roleCapabilities)
                .textFieldStyle(.roundedBorder)
            Button("Add role") {
                appModel.addRole(roleName: roleName, capabilities: InputParsing.csvToList(roleCapabilities))
                roleName = ""
                roleCapabilities = ""
                if flowActorRole.isEmpty, let firstRole = appModel.package.userRoles.first?.roleName {
                    flowActorRole = firstRole
                }
            }
            .font(BaselineTheme.Font.small)
            .foregroundColor(BaselineTheme.Color.accent)

            ForEach(appModel.package.userRoles) { role in
                VStack(alignment: .leading, spacing: BaselineTheme.Spacing.xs) {
                    Text(role.roleName)
                        .font(BaselineTheme.Font.bodyEmphasis)
                    Text(role.capabilities.joined(separator: ", "))
                        .font(BaselineTheme.Font.small)
                        .foregroundColor(BaselineTheme.Color.textSecondary)
                    Button("Remove") {
                        appModel.removeRole(id: role.id)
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

    private var scopeSection: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.m) {
            sectionTitle("Scope + Core Flows")

            TextField("Add must-have", text: $mustHaveText)
                .textFieldStyle(.roundedBorder)
            Button("Add must-have") {
                appModel.addMustHave(mustHaveText)
                mustHaveText = ""
                if selectedMustHaveID.isEmpty {
                    selectedMustHaveID = appModel.package.mustHaves.first?.id ?? ""
                }
            }
            .font(BaselineTheme.Font.small)
            .foregroundColor(BaselineTheme.Color.accent)

            ForEach(appModel.package.mustHaves) { item in
                itemRow(text: item.text) {
                    appModel.removeMustHave(id: item.id)
                }
            }

            TextField("Add exclusion", text: $exclusionText)
                .textFieldStyle(.roundedBorder)
            Button("Add exclusion") {
                appModel.addExclusion(exclusionText)
                exclusionText = ""
            }
            .font(BaselineTheme.Font.small)
            .foregroundColor(BaselineTheme.Color.accent)

            ForEach(appModel.package.exclusions) { item in
                itemRow(text: item.text) {
                    appModel.removeExclusion(id: item.id)
                }
            }

            Group {
                TextField("Flow name", text: $flowName)
                    .textFieldStyle(.roundedBorder)

                if appModel.package.userRoles.isEmpty {
                    Text("Add at least one role before defining flows.")
                        .font(BaselineTheme.Font.small)
                        .foregroundColor(BaselineTheme.Color.textSecondary)
                } else {
                    Picker("Actor role", selection: $flowActorRole) {
                        ForEach(appModel.package.userRoles, id: \.id) { role in
                            Text(role.roleName).tag(role.roleName)
                        }
                    }
                    .pickerStyle(.menu)
                }

                TextField("Flow trigger", text: $flowTrigger)
                    .textFieldStyle(.roundedBorder)
                TextField("Main steps (line breaks)", text: $flowSteps, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                TextField("Success definition", text: $flowSuccess)
                    .textFieldStyle(.roundedBorder)
                TextField("Failure definition", text: $flowFailure)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: BaselineTheme.Spacing.xs) {
                Text("Integration-critical reasons")
                    .font(BaselineTheme.Font.small)
                    .foregroundColor(BaselineTheme.Color.textSecondary)
                Toggle("Calls integration", isOn: $reasonCallsIntegration)
                Toggle("Depends on integration data", isOn: $reasonDependsOnData)
                Toggle("Writes data that must sync", isOn: $reasonWritesSync)
            }

            Button("Add core flow") {
                appModel.addCoreFlow(
                    flowName: flowName,
                    actorRole: flowActorRole,
                    trigger: flowTrigger,
                    stepsText: flowSteps,
                    success: flowSuccess,
                    failure: flowFailure,
                    integrationReasons: selectedIntegrationReasons
                )
                flowName = ""
                flowTrigger = ""
                flowSteps = ""
                flowSuccess = ""
                flowFailure = ""
                reasonCallsIntegration = false
                reasonDependsOnData = false
                reasonWritesSync = false
                selectedFlowID = appModel.package.integrationCriticalFlows.first?.id ?? ""
            }
            .font(BaselineTheme.Font.small)
            .foregroundColor(BaselineTheme.Color.accent)

            ForEach(appModel.package.coreFlows) { flow in
                VStack(alignment: .leading, spacing: BaselineTheme.Spacing.xs) {
                    Text(flow.flowName)
                        .font(BaselineTheme.Font.bodyEmphasis)
                    Text("Actor: \(flow.actorRole)")
                        .font(BaselineTheme.Font.small)
                    Text("Trigger: \(flow.trigger)")
                        .font(BaselineTheme.Font.small)
                    if flow.isIntegrationCritical {
                        Text("Integration-critical: \(flow.integrationReasons.map { $0.rawValue }.joined(separator: ", "))")
                            .font(BaselineTheme.Font.small)
                            .foregroundColor(BaselineTheme.Color.textSecondary)
                    }
                    Button("Remove") {
                        appModel.removeCoreFlow(id: flow.id)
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

    private var architectureSection: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.m) {
            sectionTitle("Data + Integrations")

            TextField("Data object name", text: $dataObjectName)
                .textFieldStyle(.roundedBorder)
            TextField("Key fields (comma-separated)", text: $dataObjectFields)
                .textFieldStyle(.roundedBorder)
            TextField("Relationships", text: $dataObjectRelationships)
                .textFieldStyle(.roundedBorder)
            TextField("Ownership/visibility", text: $dataObjectOwnership)
                .textFieldStyle(.roundedBorder)
            Button("Add data object") {
                appModel.addDataObject(
                    name: dataObjectName,
                    keyFieldsCSV: dataObjectFields,
                    relationships: dataObjectRelationships,
                    ownershipVisibility: dataObjectOwnership
                )
                dataObjectName = ""
                dataObjectFields = ""
                dataObjectRelationships = ""
                dataObjectOwnership = ""
            }
            .font(BaselineTheme.Font.small)
            .foregroundColor(BaselineTheme.Color.accent)

            ForEach(appModel.package.dataObjects) { object in
                itemRow(text: object.name) {
                    appModel.removeDataObject(id: object.id)
                }
            }

            Toggle("No required integrations", isOn: $noIntegrations)
                .onChange(of: noIntegrations) { newValue in
                    appModel.setNoIntegrations(newValue)
                }

            if !noIntegrations {
                TextField("Integration name", text: $integrationName)
                    .textFieldStyle(.roundedBorder)
                TextField("Integration purpose", text: $integrationPurpose)
                    .textFieldStyle(.roundedBorder)
                Picker("Direction", selection: $integrationDirection) {
                    ForEach(IntegrationDirection.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                Picker("Criticality", selection: $integrationCriticality) {
                    ForEach(IntegrationCriticality.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                Button("Add integration") {
                    appModel.addIntegration(
                        name: integrationName,
                        purpose: integrationPurpose,
                        direction: integrationDirection,
                        criticality: integrationCriticality
                    )
                    integrationName = ""
                    integrationPurpose = ""
                }
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.accent)
            }

            ForEach(appModel.package.requiredIntegrations) { integration in
                VStack(alignment: .leading, spacing: BaselineTheme.Spacing.xs) {
                    Text(integration.integrationName)
                        .font(BaselineTheme.Font.bodyEmphasis)
                    Text("Purpose: \(integration.purpose)")
                        .font(BaselineTheme.Font.small)
                    Text("Criticality: \(integration.criticality.rawValue)")
                        .font(BaselineTheme.Font.small)
                    Button("Remove") {
                        appModel.removeIntegration(id: integration.id)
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

    private var validationSection: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.m) {
            sectionTitle("Constraints + Acceptance")

            TextField("Timeline constraint", text: $timelineConstraint)
                .textFieldStyle(.roundedBorder)
            TextField("Budget constraint", text: $budgetConstraint)
                .textFieldStyle(.roundedBorder)
            TextField("Risk/compliance constraint", text: $riskConstraint)
                .textFieldStyle(.roundedBorder)
            Toggle("Runtime model acknowledged (managed hosting, no BYO cloud/keys in v1)", isOn: $runtimeAcknowledged)

            Divider()

            Picker("Acceptance type", selection: $acceptanceMode) {
                ForEach(AcceptanceDraftMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            if acceptanceMode == .mustHave {
                if appModel.package.mustHaves.isEmpty {
                    Text("Add must-haves first.")
                        .font(BaselineTheme.Font.small)
                        .foregroundColor(BaselineTheme.Color.textSecondary)
                } else {
                    Picker("Must-have", selection: $selectedMustHaveID) {
                        ForEach(appModel.package.mustHaves, id: \.id) { item in
                            Text(item.text).tag(item.id)
                        }
                    }
                    .pickerStyle(.menu)
                }
            } else {
                if appModel.package.integrationCriticalFlows.isEmpty {
                    Text("Add an integration-critical flow first.")
                        .font(BaselineTheme.Font.small)
                        .foregroundColor(BaselineTheme.Color.textSecondary)
                } else {
                    Picker("Integration-critical flow", selection: $selectedFlowID) {
                        ForEach(appModel.package.integrationCriticalFlows, id: \.id) { flow in
                            Text(flow.flowName).tag(flow.id)
                        }
                    }
                    .pickerStyle(.menu)

                    Picker("Path type", selection: $integrationPathType) {
                        Text("Happy path").tag(IntegrationPathType.integrationHappy)
                        Text("Failure path").tag(IntegrationPathType.integrationFailure)
                    }
                    .pickerStyle(.segmented)
                }
            }

            TextField("Acceptance check title", text: $acceptanceTitle)
                .textFieldStyle(.roundedBorder)
            TextField("Pass condition", text: $acceptancePass)
                .textFieldStyle(.roundedBorder)
            TextField("Fail condition", text: $acceptanceFail)
                .textFieldStyle(.roundedBorder)

            Button("Add acceptance check") {
                let mappedRef = acceptanceMode == .mustHave ? selectedMustHaveID : selectedFlowID
                appModel.addAcceptanceCheck(
                    title: acceptanceTitle,
                    mappedType: acceptanceMode == .mustHave ? .mustHave : .integrationPath,
                    mappedRef: mappedRef,
                    pathType: acceptanceMode == .mustHave ? .none : integrationPathType,
                    passCondition: acceptancePass,
                    failCondition: acceptanceFail
                )
                acceptanceTitle = ""
                acceptancePass = ""
                acceptanceFail = ""
            }
            .font(BaselineTheme.Font.small)
            .foregroundColor(BaselineTheme.Color.accent)

            ForEach(appModel.package.acceptanceChecks) { check in
                VStack(alignment: .leading, spacing: BaselineTheme.Spacing.xs) {
                    Text(check.title)
                        .font(BaselineTheme.Font.bodyEmphasis)
                    Text("Type: \(check.mappedType.rawValue)")
                        .font(BaselineTheme.Font.small)
                        .foregroundColor(BaselineTheme.Color.textSecondary)
                    Text("Pass: \(check.passCondition)")
                        .font(BaselineTheme.Font.small)
                    Text("Fail: \(check.failCondition)")
                        .font(BaselineTheme.Font.small)
                    Button("Remove") {
                        appModel.removeAcceptanceCheck(id: check.id)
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

    private var selectedIntegrationReasons: [IntegrationCriticalReason] {
        var reasons: [IntegrationCriticalReason] = []
        if reasonCallsIntegration { reasons.append(.callsIntegration) }
        if reasonDependsOnData { reasons.append(.dependsOnIntegrationData) }
        if reasonWritesSync { reasons.append(.writesSyncData) }
        return reasons
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(BaselineTheme.Font.bodyEmphasis)
            .foregroundColor(BaselineTheme.Color.textPrimary)
    }

    private func itemRow(text: String, onRemove: @escaping () -> Void) -> some View {
        HStack {
            Text(text)
                .font(BaselineTheme.Font.body)
            Spacer()
            Button("Remove", action: onRemove)
                .font(BaselineTheme.Font.small)
                .foregroundColor(.red)
        }
        .padding(BaselineTheme.Spacing.s)
        .background(BaselineTheme.Color.surface)
        .cornerRadius(BaselineTheme.Radius.s)
    }

    private func loadDraft() {
        primaryOutcome = appModel.package.primaryOutcome
        timelineConstraint = appModel.package.timelineConstraint
        budgetConstraint = appModel.package.budgetConstraint
        riskConstraint = appModel.package.riskComplianceConstraint
        runtimeAcknowledged = appModel.package.runtimeAcknowledged
        noIntegrations = appModel.package.explicitNoIntegrations

        if let firstRole = appModel.package.userRoles.first?.roleName {
            flowActorRole = firstRole
        }
        if let firstMustHave = appModel.package.mustHaves.first?.id {
            selectedMustHaveID = firstMustHave
        }
        if let firstFlow = appModel.package.integrationCriticalFlows.first?.id {
            selectedFlowID = firstFlow
        }
    }

    private func syncDraftFieldsToPackage() {
        appModel.package.primaryOutcome = primaryOutcome.trimmingCharacters(in: .whitespacesAndNewlines)
        appModel.package.timelineConstraint = timelineConstraint.trimmingCharacters(in: .whitespacesAndNewlines)
        appModel.package.budgetConstraint = budgetConstraint.trimmingCharacters(in: .whitespacesAndNewlines)
        appModel.package.riskComplianceConstraint = riskConstraint.trimmingCharacters(in: .whitespacesAndNewlines)
        appModel.package.runtimeAcknowledged = runtimeAcknowledged
        appModel.save(sourceRef: "chapter_sync")
    }
}
