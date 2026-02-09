import Foundation
import SwiftUI

@MainActor
final class AppViewModel: ObservableObject {
    enum Screen {
        case welcome
        case checkIn
        case summary
        case guidance
        case preferences
    }

    @Published var screen: Screen = .welcome
    @Published var package: BuildPackage
    @Published var lockResult: LockGateResult = .empty
    @Published var notice: String?
    @Published var foundryChapter: FoundryChapter = .identity

    let sessionId: String

    init() {
        sessionId = SessionManager.shared.sessionId
        if let cached = LocalStore.loadPackage() {
            package = cached
        } else {
            package = BuildPackage.empty(sessionID: sessionId)
        }
        evaluateLockGate()
    }

    func save(sourceRef: String = "manual_edit") {
        package.updatedAt = Date()
        package.seedProvenanceForCurrentFields(sourceType: .userStated, sourceRef: sourceRef)
        LocalStore.savePackage(package)
        evaluateLockGate()
    }

    func evaluateLockGate() {
        lockResult = LockGateEvaluator.evaluate(package)
    }

    func moveToCheckIn() {
        package.seedProvenanceForCurrentFields(sourceType: .userStated, sourceRef: "welcome")
        save(sourceRef: "welcome")
        withAnimation { screen = .checkIn }
    }

    func moveToSummary() {
        save(sourceRef: "inputs")
        withAnimation { screen = .summary }
    }

    func addRole(roleName: String, capabilities: [String]) {
        let trimmedRole = roleName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCapabilities = capabilities.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        guard !trimmedRole.isEmpty, !trimmedCapabilities.isEmpty else { return }

        package.userRoles.append(UserRole(roleName: trimmedRole, capabilities: trimmedCapabilities))
        save(sourceRef: "role_entry")
    }

    func removeRole(id: String) {
        package.userRoles.removeAll { $0.id == id }
        save(sourceRef: "role_remove")
    }

    func addMustHave(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        package.mustHaves.append(ScopeItem(text: trimmed))
        save(sourceRef: "scope_must_have")
    }

    func addExclusion(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        package.exclusions.append(ScopeItem(text: trimmed))
        save(sourceRef: "scope_exclusion")
    }

    func removeMustHave(id: String) {
        package.mustHaves.removeAll { $0.id == id }
        package.acceptanceChecks.removeAll { $0.mappedType == .mustHave && $0.mappedRef == id }
        save(sourceRef: "scope_remove")
    }

    func removeExclusion(id: String) {
        package.exclusions.removeAll { $0.id == id }
        save(sourceRef: "scope_remove")
    }

    func addCoreFlow(
        flowName: String,
        actorRole: String,
        trigger: String,
        stepsText: String,
        success: String,
        failure: String,
        integrationReasons: [IntegrationCriticalReason]
    ) {
        let name = flowName.trimmingCharacters(in: .whitespacesAndNewlines)
        let role = actorRole.trimmingCharacters(in: .whitespacesAndNewlines)
        let trig = trigger.trimmingCharacters(in: .whitespacesAndNewlines)
        let succ = success.trimmingCharacters(in: .whitespacesAndNewlines)
        let fail = failure.trimmingCharacters(in: .whitespacesAndNewlines)
        let steps = InputParsing.lineBreakToList(stepsText)

        guard !name.isEmpty, !role.isEmpty, !trig.isEmpty, !succ.isEmpty, !fail.isEmpty else { return }

        package.coreFlows.append(
            CoreFlow(
                flowName: name,
                actorRole: role,
                trigger: trig,
                mainSteps: steps,
                successDefinition: succ,
                failureDefinition: fail,
                integrationReasons: integrationReasons
            )
        )
        save(sourceRef: "flow_entry")
    }

    func removeCoreFlow(id: String) {
        package.coreFlows.removeAll { $0.id == id }
        package.acceptanceChecks.removeAll { $0.mappedType == .integrationPath && $0.mappedRef == id }
        save(sourceRef: "flow_remove")
    }

    func addDataObject(name: String, keyFieldsCSV: String, relationships: String, ownershipVisibility: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        package.dataObjects.append(
            DataObject(
                name: trimmedName,
                keyFields: InputParsing.csvToList(keyFieldsCSV),
                relationships: relationships.trimmingCharacters(in: .whitespacesAndNewlines),
                ownershipVisibility: ownershipVisibility.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        )
        save(sourceRef: "data_object_entry")
    }

    func removeDataObject(id: String) {
        package.dataObjects.removeAll { $0.id == id }
        save(sourceRef: "data_object_remove")
    }

    func addIntegration(name: String, purpose: String, direction: IntegrationDirection, criticality: IntegrationCriticality) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPurpose = purpose.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, !trimmedPurpose.isEmpty else { return }

        package.requiredIntegrations.append(
            IntegrationRequirement(
                integrationName: trimmedName,
                purpose: trimmedPurpose,
                direction: direction,
                criticality: criticality
            )
        )
        package.explicitNoIntegrations = false
        save(sourceRef: "integration_entry")
    }

    func removeIntegration(id: String) {
        package.requiredIntegrations.removeAll { $0.id == id }
        save(sourceRef: "integration_remove")
    }

    func setNoIntegrations(_ value: Bool) {
        package.explicitNoIntegrations = value
        if value {
            package.requiredIntegrations = []
            package.acceptanceChecks.removeAll { $0.mappedType == .integrationPath }
        }
        save(sourceRef: "integration_decision")
    }

    func addAcceptanceCheck(
        title: String,
        mappedType: AcceptanceMappedType,
        mappedRef: String,
        pathType: IntegrationPathType,
        passCondition: String,
        failCondition: String
    ) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let pass = passCondition.trimmingCharacters(in: .whitespacesAndNewlines)
        let fail = failCondition.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty, !mappedRef.isEmpty, !pass.isEmpty, !fail.isEmpty else { return }

        package.acceptanceChecks.append(
            AcceptanceCheck(
                title: trimmedTitle,
                mappedType: mappedType,
                mappedRef: mappedRef,
                pathType: pathType,
                passCondition: pass,
                failCondition: fail
            )
        )
        save(sourceRef: "acceptance_entry")
    }

    func removeAcceptanceCheck(id: String) {
        package.acceptanceChecks.removeAll { $0.id == id }
        save(sourceRef: "acceptance_remove")
    }

    func addAssumption(statement: String, impact: AssumptionImpact, touchesLockCritical: Bool) {
        let trimmed = statement.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        package.assumptions.append(
            Assumption(
                statement: trimmed,
                impactLevel: impact,
                approvalStatus: .pending,
                touchesLockCritical: touchesLockCritical
            )
        )
        save(sourceRef: "assumption_entry")
    }

    func updateAssumptionStatus(id: String, status: AssumptionApprovalStatus) {
        guard let index = package.assumptions.firstIndex(where: { $0.id == id }) else { return }
        package.assumptions[index].approvalStatus = status
        let sourceType: SourceType = status == .approved ? .approvedAssumption : .userStated
        package.upsertProvenance(
            key: "assumption:\(id):approval",
            label: "Assumption approval",
            sourceType: sourceType,
            sourceRef: "assumption_status"
        )
        save(sourceRef: "assumption_status")
    }

    func addBlocker(question: String, touch: BlockerTouch, owner: String, status: BlockerStatus, movedOutOfWillBuild: Bool) {
        let trimmedQuestion = question.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedOwner = owner.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuestion.isEmpty, !trimmedOwner.isEmpty else { return }

        package.blockers.append(
            Blocker(
                question: trimmedQuestion,
                touches: [touch],
                owner: trimmedOwner,
                status: status,
                blockedScopeMovedOutOfWillBuild: movedOutOfWillBuild
            )
        )
        save(sourceRef: "blocker_entry")
    }

    func updateBlockerStatus(id: String, status: BlockerStatus) {
        guard let index = package.blockers.firstIndex(where: { $0.id == id }) else { return }
        package.blockers[index].status = status
        save(sourceRef: "blocker_status")
    }

    func updateBlockerMovedOut(id: String, movedOut: Bool) {
        guard let index = package.blockers.firstIndex(where: { $0.id == id }) else { return }
        package.blockers[index].blockedScopeMovedOutOfWillBuild = movedOut
        save(sourceRef: "blocker_scope_shift")
    }

    func removeBlocker(id: String) {
        package.blockers.removeAll { $0.id == id }
        save(sourceRef: "blocker_remove")
    }

    func runLockGate() {
        package.seedProvenanceForCurrentFields(sourceType: .userStated, sourceRef: "lockgate_eval")
        save(sourceRef: "lockgate_eval")
    }

    @discardableResult
    func attemptLock() -> Bool {
        runLockGate()
        guard lockResult.isPass else {
            notice = "LockGate failed. Resolve failing checks before locking."
            return false
        }

        package.status = .locked
        package.finalLockConfirmation = true
        save(sourceRef: "lock_commit")
        notice = "LockGate PASS. Package locked for build."
        return true
    }

    func loadDemo(mode: BuildMode) {
        switch mode {
        case .creative:
            package = BuildPackage.demoFoundry(sessionID: sessionId)
            package.mode = .creative
        case .foundry:
            package = BuildPackage.demoFoundry(sessionID: sessionId)
        }
        save(sourceRef: "demo_load")
        withAnimation { screen = .checkIn }
    }
}
