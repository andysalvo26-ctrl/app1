import Foundation

enum BuildMode: String, Codable, CaseIterable, Identifiable {
    case creative = "Creative"
    case foundry = "Foundry"

    var id: String { rawValue }
}

enum AppPlatform: String, Codable, CaseIterable, Identifiable {
    case iOS = "iOS"
    case web = "Web"

    var id: String { rawValue }
}

enum LogoChoice: String, Codable, CaseIterable, Identifiable {
    case uploaded = "Uploaded Logo"
    case placeholder = "Placeholder Logo"

    var id: String { rawValue }
}

enum PackageStatus: String, Codable {
    case draft
    case locked
}

enum SourceType: String, Codable, CaseIterable, Identifiable {
    case userStated = "user_stated"
    case approvedAssumption = "approved_assumption"
    case unknown

    var id: String { rawValue }
}

struct ProvenanceRecord: Codable, Identifiable, Hashable {
    let id: String
    var key: String
    var label: String
    var sourceType: SourceType
    var sourceRef: String
    var updatedAt: Date

    init(
        id: String = UUID().uuidString,
        key: String,
        label: String,
        sourceType: SourceType,
        sourceRef: String,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.key = key
        self.label = label
        self.sourceType = sourceType
        self.sourceRef = sourceRef
        self.updatedAt = updatedAt
    }
}

struct UserRole: Codable, Identifiable, Hashable {
    let id: String
    var roleName: String
    var capabilities: [String]

    init(id: String = UUID().uuidString, roleName: String, capabilities: [String]) {
        self.id = id
        self.roleName = roleName
        self.capabilities = capabilities
    }
}

struct ScopeItem: Codable, Identifiable, Hashable {
    let id: String
    var text: String

    init(id: String = UUID().uuidString, text: String) {
        self.id = id
        self.text = text
    }
}

struct CoreFlow: Codable, Identifiable, Hashable {
    let id: String
    var flowName: String
    var actorRole: String
    var trigger: String
    var mainSteps: [String]
    var successDefinition: String
    var failureDefinition: String
    var integrationReasons: [IntegrationCriticalReason]

    init(
        id: String = UUID().uuidString,
        flowName: String,
        actorRole: String,
        trigger: String,
        mainSteps: [String],
        successDefinition: String,
        failureDefinition: String,
        integrationReasons: [IntegrationCriticalReason]
    ) {
        self.id = id
        self.flowName = flowName
        self.actorRole = actorRole
        self.trigger = trigger
        self.mainSteps = mainSteps
        self.successDefinition = successDefinition
        self.failureDefinition = failureDefinition
        self.integrationReasons = integrationReasons
    }

    var isIntegrationCritical: Bool {
        !integrationReasons.isEmpty
    }
}

enum IntegrationCriticalReason: String, Codable, CaseIterable, Identifiable {
    case callsIntegration = "Calls integration"
    case dependsOnIntegrationData = "Depends on integration data"
    case writesSyncData = "Writes data that must sync"

    var id: String { rawValue }
}

struct DataObject: Codable, Identifiable, Hashable {
    let id: String
    var name: String
    var keyFields: [String]
    var relationships: String
    var ownershipVisibility: String

    init(
        id: String = UUID().uuidString,
        name: String,
        keyFields: [String],
        relationships: String,
        ownershipVisibility: String
    ) {
        self.id = id
        self.name = name
        self.keyFields = keyFields
        self.relationships = relationships
        self.ownershipVisibility = ownershipVisibility
    }
}

enum IntegrationDirection: String, Codable, CaseIterable, Identifiable {
    case read
    case write
    case both

    var id: String { rawValue }
}

enum IntegrationCriticality: String, Codable, CaseIterable, Identifiable {
    case low
    case medium
    case high

    var id: String { rawValue }
}

struct IntegrationRequirement: Codable, Identifiable, Hashable {
    let id: String
    var integrationName: String
    var purpose: String
    var direction: IntegrationDirection
    var criticality: IntegrationCriticality

    init(
        id: String = UUID().uuidString,
        integrationName: String,
        purpose: String,
        direction: IntegrationDirection,
        criticality: IntegrationCriticality
    ) {
        self.id = id
        self.integrationName = integrationName
        self.purpose = purpose
        self.direction = direction
        self.criticality = criticality
    }
}

enum AcceptanceMappedType: String, Codable, CaseIterable, Identifiable {
    case mustHave
    case integrationPath

    var id: String { rawValue }
}

enum IntegrationPathType: String, Codable, CaseIterable, Identifiable {
    case none
    case integrationHappy = "integration_happy"
    case integrationFailure = "integration_failure"

    var id: String { rawValue }
}

struct AcceptanceCheck: Codable, Identifiable, Hashable {
    let id: String
    var title: String
    var mappedType: AcceptanceMappedType
    var mappedRef: String
    var pathType: IntegrationPathType
    var passCondition: String
    var failCondition: String

    init(
        id: String = UUID().uuidString,
        title: String,
        mappedType: AcceptanceMappedType,
        mappedRef: String,
        pathType: IntegrationPathType,
        passCondition: String,
        failCondition: String
    ) {
        self.id = id
        self.title = title
        self.mappedType = mappedType
        self.mappedRef = mappedRef
        self.pathType = pathType
        self.passCondition = passCondition
        self.failCondition = failCondition
    }
}

enum AssumptionImpact: String, Codable, CaseIterable, Identifiable {
    case low
    case high

    var id: String { rawValue }
}

enum AssumptionApprovalStatus: String, Codable, CaseIterable, Identifiable {
    case pending
    case approved
    case rejected

    var id: String { rawValue }
}

struct Assumption: Codable, Identifiable, Hashable {
    let id: String
    var statement: String
    var impactLevel: AssumptionImpact
    var approvalStatus: AssumptionApprovalStatus
    var touchesLockCritical: Bool

    init(
        id: String = UUID().uuidString,
        statement: String,
        impactLevel: AssumptionImpact,
        approvalStatus: AssumptionApprovalStatus,
        touchesLockCritical: Bool
    ) {
        self.id = id
        self.statement = statement
        self.impactLevel = impactLevel
        self.approvalStatus = approvalStatus
        self.touchesLockCritical = touchesLockCritical
    }
}

enum BlockerTouch: String, Codable, CaseIterable, Identifiable {
    case mustHave
    case requiredIntegration
    case acceptanceCheck
    case riskComplianceConstraint
    case coreFlowOutcome
    case other

    var id: String { rawValue }

    var isBuildBlockingTarget: Bool {
        switch self {
        case .mustHave, .requiredIntegration, .acceptanceCheck, .riskComplianceConstraint, .coreFlowOutcome:
            return true
        case .other:
            return false
        }
    }
}

enum BlockerStatus: String, Codable, CaseIterable, Identifiable {
    case open
    case resolved
    case deferredNonBlocking = "deferred_non_blocking"
    case deferredBlocking = "deferred_blocking"

    var id: String { rawValue }
}

struct Blocker: Codable, Identifiable, Hashable {
    let id: String
    var question: String
    var touches: [BlockerTouch]
    var owner: String
    var status: BlockerStatus
    var blockedScopeMovedOutOfWillBuild: Bool

    init(
        id: String = UUID().uuidString,
        question: String,
        touches: [BlockerTouch],
        owner: String,
        status: BlockerStatus,
        blockedScopeMovedOutOfWillBuild: Bool
    ) {
        self.id = id
        self.question = question
        self.touches = touches
        self.owner = owner
        self.status = status
        self.blockedScopeMovedOutOfWillBuild = blockedScopeMovedOutOfWillBuild
    }

    var isBuildBlocking: Bool {
        touches.contains(where: { $0.isBuildBlockingTarget })
    }
}

struct BuildPackage: Codable {
    var packageID: String
    var mode: BuildMode
    var version: Int
    var decisionOwner: String
    var status: PackageStatus
    var createdAt: Date
    var updatedAt: Date

    var platform: AppPlatform?
    var appName: String
    var companyName: String
    var logoChoice: LogoChoice

    var userRoles: [UserRole]

    var primaryOutcome: String
    var mustHaves: [ScopeItem]
    var exclusions: [ScopeItem]
    var deferredItems: [String]

    var coreFlows: [CoreFlow]
    var dataObjects: [DataObject]

    var requiredIntegrations: [IntegrationRequirement]
    var explicitNoIntegrations: Bool

    var timelineConstraint: String
    var budgetConstraint: String
    var riskComplianceConstraint: String
    var runtimeAcknowledged: Bool

    var acceptanceChecks: [AcceptanceCheck]
    var assumptions: [Assumption]
    var blockers: [Blocker]
    var provenance: [ProvenanceRecord]

    var finalLockConfirmation: Bool

    static func empty(sessionID: String) -> BuildPackage {
        let now = Date()
        return BuildPackage(
            packageID: "pkg-\(sessionID)",
            mode: .creative,
            version: 1,
            decisionOwner: "",
            status: .draft,
            createdAt: now,
            updatedAt: now,
            platform: nil,
            appName: "",
            companyName: "",
            logoChoice: .placeholder,
            userRoles: [],
            primaryOutcome: "",
            mustHaves: [],
            exclusions: [],
            deferredItems: [],
            coreFlows: [],
            dataObjects: [],
            requiredIntegrations: [],
            explicitNoIntegrations: false,
            timelineConstraint: "",
            budgetConstraint: "",
            riskComplianceConstraint: "",
            runtimeAcknowledged: false,
            acceptanceChecks: [],
            assumptions: [],
            blockers: [],
            provenance: [],
            finalLockConfirmation: false
        )
    }

    static func demoFoundry(sessionID: String) -> BuildPackage {
        var package = BuildPackage.empty(sessionID: sessionID)
        package.mode = .foundry
        package.platform = .iOS
        package.appName = "ShipFirst Demo"
        package.companyName = "Studio North"
        package.decisionOwner = "Founder"
        package.logoChoice = .placeholder
        package.userRoles = [
            UserRole(roleName: "Owner", capabilities: [
                "can create projects",
                "can assign contributors",
                "can publish updates",
                "can review blockers",
                "can approve releases"
            ]),
            UserRole(roleName: "Contributor", capabilities: [
                "can submit updates",
                "can edit assigned tasks",
                "can comment on blockers"
            ])
        ]
        package.primaryOutcome = "Ship client apps with fewer rework cycles in one week."
        package.mustHaves = [
            ScopeItem(text: "Create project package"),
            ScopeItem(text: "Track blocker ledger"),
            ScopeItem(text: "Lock package before build")
        ]
        package.exclusions = [
            ScopeItem(text: "No marketplace in v1")
        ]
        package.coreFlows = [
            CoreFlow(
                flowName: "Create package",
                actorRole: "Owner",
                trigger: "Owner starts a new project",
                mainSteps: ["Set goals", "Set scope", "Save package"],
                successDefinition: "Package draft saved with scope and constraints",
                failureDefinition: "Missing lock-critical fields blocks save to review",
                integrationReasons: []
            ),
            CoreFlow(
                flowName: "Push package summary",
                actorRole: "Owner",
                trigger: "Owner requests status sync",
                mainSteps: ["Collect package summary", "Send to external CRM"],
                successDefinition: "Summary appears in CRM record",
                failureDefinition: "Sync error logged and visible to owner",
                integrationReasons: [.callsIntegration, .writesSyncData]
            )
        ]
        package.dataObjects = [
            DataObject(
                name: "ProjectPackage",
                keyFields: ["name", "outcome", "status"],
                relationships: "ProjectPackage has many blockers and acceptance checks",
                ownershipVisibility: "Owner can view/edit, Contributor can view"
            )
        ]
        package.requiredIntegrations = [
            IntegrationRequirement(
                integrationName: "CRM",
                purpose: "sync package status to account",
                direction: .write,
                criticality: .medium
            )
        ]
        package.timelineConstraint = "First internal release in 2 weeks"
        package.budgetConstraint = "No paid third-party service in v1"
        package.riskComplianceConstraint = "Audit trail required for lock events"
        package.runtimeAcknowledged = true
        if let mustHave = package.mustHaves.first {
            package.acceptanceChecks.append(
                AcceptanceCheck(
                    title: "Package can be created",
                    mappedType: .mustHave,
                    mappedRef: mustHave.id,
                    pathType: .none,
                    passCondition: "Owner creates package and sees it in review",
                    failCondition: "Package create fails or missing required sections"
                )
            )
        }
        if let integrationFlow = package.coreFlows.last {
            package.acceptanceChecks.append(
                AcceptanceCheck(
                    title: "CRM sync happy path",
                    mappedType: .integrationPath,
                    mappedRef: integrationFlow.id,
                    pathType: .integrationHappy,
                    passCondition: "Summary sync succeeds",
                    failCondition: "Owner sees stale external state"
                )
            )
            package.acceptanceChecks.append(
                AcceptanceCheck(
                    title: "CRM sync failure path",
                    mappedType: .integrationPath,
                    mappedRef: integrationFlow.id,
                    pathType: .integrationFailure,
                    passCondition: "Failure is visible and retriable",
                    failCondition: "Failure hidden from owner"
                )
            )
        }
        package.assumptions = [
            Assumption(statement: "CRM supports webhook retries", impactLevel: .high, approvalStatus: .approved, touchesLockCritical: true)
        ]
        package.blockers = [
            Blocker(
                question: "Who owns CRM credentials?",
                touches: [.requiredIntegration],
                owner: "Founder",
                status: .resolved,
                blockedScopeMovedOutOfWillBuild: false
            )
        ]
        package.seedProvenanceForCurrentFields(sourceType: .userStated, sourceRef: "demo_seed")
        return package
    }

    var integrationCriticalFlows: [CoreFlow] {
        coreFlows.filter { $0.isIntegrationCritical }
    }

    var hasExplicitIntegrationsDecision: Bool {
        explicitNoIntegrations || !requiredIntegrations.isEmpty
    }

    mutating func upsertProvenance(key: String, label: String, sourceType: SourceType, sourceRef: String) {
        if let idx = provenance.firstIndex(where: { $0.key == key }) {
            provenance[idx].label = label
            provenance[idx].sourceType = sourceType
            provenance[idx].sourceRef = sourceRef
            provenance[idx].updatedAt = Date()
        } else {
            provenance.append(ProvenanceRecord(key: key, label: label, sourceType: sourceType, sourceRef: sourceRef))
        }
    }

    mutating func seedProvenanceForCurrentFields(sourceType: SourceType, sourceRef: String) {
        if !primaryOutcome.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            upsertProvenance(key: "primary_outcome", label: "Primary outcome", sourceType: sourceType, sourceRef: sourceRef)
        }

        for item in mustHaves {
            upsertProvenance(key: "must_have:\(item.id)", label: "Must-have: \(item.text)", sourceType: sourceType, sourceRef: sourceRef)
        }

        for item in exclusions {
            upsertProvenance(key: "exclusion:\(item.id)", label: "Exclusion: \(item.text)", sourceType: sourceType, sourceRef: sourceRef)
        }

        for flow in coreFlows {
            upsertProvenance(key: "flow:\(flow.id):actor_role", label: "Flow actor role: \(flow.flowName)", sourceType: sourceType, sourceRef: sourceRef)
            upsertProvenance(key: "flow:\(flow.id):trigger", label: "Flow trigger: \(flow.flowName)", sourceType: sourceType, sourceRef: sourceRef)
            upsertProvenance(key: "flow:\(flow.id):success", label: "Flow success: \(flow.flowName)", sourceType: sourceType, sourceRef: sourceRef)
            upsertProvenance(key: "flow:\(flow.id):failure", label: "Flow failure: \(flow.flowName)", sourceType: sourceType, sourceRef: sourceRef)
        }

        for integration in requiredIntegrations {
            upsertProvenance(key: "integration:\(integration.id):purpose", label: "Integration purpose: \(integration.integrationName)", sourceType: sourceType, sourceRef: sourceRef)
            upsertProvenance(key: "integration:\(integration.id):criticality", label: "Integration criticality: \(integration.integrationName)", sourceType: sourceType, sourceRef: sourceRef)
        }

        if !timelineConstraint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            upsertProvenance(key: "constraint:timeline", label: "Timeline constraint", sourceType: sourceType, sourceRef: sourceRef)
        }
        if !budgetConstraint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            upsertProvenance(key: "constraint:budget", label: "Budget constraint", sourceType: sourceType, sourceRef: sourceRef)
        }
        if !riskComplianceConstraint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            upsertProvenance(key: "constraint:risk_compliance", label: "Risk/compliance constraint", sourceType: sourceType, sourceRef: sourceRef)
        }

        for check in acceptanceChecks {
            upsertProvenance(key: "acceptance:\(check.id)", label: "Acceptance check: \(check.title)", sourceType: sourceType, sourceRef: sourceRef)
        }

        for assumption in assumptions where assumption.impactLevel == .high {
            upsertProvenance(key: "assumption:\(assumption.id):approval", label: "Assumption approval", sourceType: .approvedAssumption, sourceRef: sourceRef)
        }

        for blocker in blockers {
            upsertProvenance(key: "blocker:\(blocker.id):question", label: "Blocker question", sourceType: sourceType, sourceRef: sourceRef)
            upsertProvenance(key: "blocker:\(blocker.id):owner", label: "Blocker owner", sourceType: sourceType, sourceRef: sourceRef)
            upsertProvenance(key: "blocker:\(blocker.id):status", label: "Blocker status", sourceType: sourceType, sourceRef: sourceRef)
        }
    }

    func minimumProvenanceKeys() -> [String] {
        var keys: [String] = ["primary_outcome", "constraint:timeline", "constraint:budget", "constraint:risk_compliance"]

        keys.append(contentsOf: mustHaves.map { "must_have:\($0.id)" })
        keys.append(contentsOf: exclusions.map { "exclusion:\($0.id)" })

        for flow in coreFlows {
            keys.append("flow:\(flow.id):actor_role")
            keys.append("flow:\(flow.id):trigger")
            keys.append("flow:\(flow.id):success")
            keys.append("flow:\(flow.id):failure")
        }

        for integration in requiredIntegrations {
            keys.append("integration:\(integration.id):purpose")
            keys.append("integration:\(integration.id):criticality")
        }

        keys.append(contentsOf: acceptanceChecks.map { "acceptance:\($0.id)" })

        for assumption in assumptions where assumption.impactLevel == .high {
            keys.append("assumption:\(assumption.id):approval")
        }

        for blocker in blockers {
            keys.append("blocker:\(blocker.id):question")
            keys.append("blocker:\(blocker.id):owner")
            keys.append("blocker:\(blocker.id):status")
        }

        return keys
    }
}

struct LockGateCheck: Identifiable {
    let id = UUID()
    let number: Int
    let title: String
    let passed: Bool
    let detail: String
}

struct LockGateResult {
    let checks: [LockGateCheck]

    var isPass: Bool {
        checks.allSatisfy { $0.passed }
    }

    static let empty = LockGateResult(checks: [])
}

enum LockGateEvaluator {
    static func evaluate(_ package: BuildPackage) -> LockGateResult {
        var checks: [LockGateCheck] = []

        let roleNames = Set(package.userRoles.map { normalize($0.roleName) })
        let integrationCriticalFlowIDs = Set(package.integrationCriticalFlows.map { $0.id })

        checks.append(check(1, "Decision owner confirmed", !trim(package.decisionOwner).isEmpty, "Decision owner is required."))
        checks.append(check(2, "Platform + app + company present", package.platform != nil && !trim(package.appName).isEmpty && !trim(package.companyName).isEmpty, "Platform, app name, and company name are required."))

        let capabilityStatementValid = package.userRoles.allSatisfy { role in
            !trim(role.roleName).isEmpty && !role.capabilities.isEmpty && role.capabilities.allSatisfy(isCapabilityStatement)
        }
        checks.append(check(3, "Role capability format", !package.userRoles.isEmpty && capabilityStatementValid, "Each role needs verb+object capabilities."))

        let capabilityMinimum: Bool = {
            guard !package.userRoles.isEmpty else { return false }
            if package.userRoles.count == 1 {
                let c = package.userRoles[0].capabilities.count
                return c >= 5 && c <= 8
            }
            return package.userRoles.allSatisfy { $0.capabilities.count >= 3 }
        }()
        checks.append(check(4, "Capability minimum", capabilityMinimum, "Need >=3 capabilities per role, or 5-8 for single-role apps."))

        checks.append(check(5, "Primary outcome exists", !trim(package.primaryOutcome).isEmpty, "Primary outcome is required."))
        checks.append(check(6, "Scope boundaries exist", !package.mustHaves.isEmpty && !package.exclusions.isEmpty, "Need at least one must-have and one exclusion."))

        let flowsComplete = !package.coreFlows.isEmpty && package.coreFlows.allSatisfy {
            !trim($0.flowName).isEmpty && !trim($0.actorRole).isEmpty && !trim($0.trigger).isEmpty && !trim($0.successDefinition).isEmpty && !trim($0.failureDefinition).isEmpty
        }
        checks.append(check(7, "Core flows complete", flowsComplete, "Each flow needs actor role, trigger, success, and failure definitions."))

        let actorRoleCoverage = package.coreFlows.allSatisfy { roleNames.contains(normalize($0.actorRole)) }
        checks.append(check(8, "Flow actor roles map to declared roles", actorRoleCoverage, "Every flow actor role must exist in user roles."))

        let explicitIntegrations = package.hasExplicitIntegrationsDecision && package.requiredIntegrations.allSatisfy {
            !trim($0.integrationName).isEmpty && !trim($0.purpose).isEmpty
        }
        checks.append(check(9, "Integrations are explicit", explicitIntegrations, "Set required integrations or explicit none, with purpose and criticality."))

        let hardConstraintsPresent = !trim(package.timelineConstraint).isEmpty && !trim(package.budgetConstraint).isEmpty && !trim(package.riskComplianceConstraint).isEmpty
        checks.append(check(10, "Hard constraints captured", hardConstraintsPresent, "Timeline, budget, and risk/compliance constraints are required."))

        let mustHaveCoverage = package.mustHaves.allSatisfy { item in
            package.acceptanceChecks.contains(where: { $0.mappedType == .mustHave && $0.mappedRef == item.id })
        }
        let integrationCoverage = integrationCriticalFlowIDs.allSatisfy { flowID in
            package.acceptanceChecks.contains(where: { $0.mappedType == .integrationPath && $0.mappedRef == flowID })
        }
        checks.append(check(11, "Acceptance coverage exists", mustHaveCoverage && integrationCoverage, "Need acceptance checks for each must-have and each integration-critical path."))

        let integrationHappyAndFailureCoverage = integrationCriticalFlowIDs.allSatisfy { flowID in
            let flowChecks = package.acceptanceChecks.filter { $0.mappedType == .integrationPath && $0.mappedRef == flowID }
            let hasHappy = flowChecks.contains(where: { $0.pathType == .integrationHappy })
            let hasFailure = flowChecks.contains(where: { $0.pathType == .integrationFailure })
            return hasHappy && hasFailure
        }
        checks.append(check(12, "Integration happy + failure paths covered", integrationHappyAndFailureCoverage, "Each integration-critical path needs happy and failure acceptance checks."))

        let highImpactAssumptionsApproved = package.assumptions
            .filter { $0.impactLevel == .high && $0.touchesLockCritical }
            .allSatisfy { $0.approvalStatus != .pending }
        checks.append(check(13, "High-impact assumptions approved", highImpactAssumptionsApproved, "High-impact lock-critical assumptions cannot be pending."))

        let blockerStatusesValid = package.blockers.allSatisfy { blocker in
            !trim(blocker.question).isEmpty && !trim(blocker.owner).isEmpty && !blocker.touches.isEmpty
        }
        checks.append(check(14, "Blocker records complete", blockerStatusesValid, "Each blocker needs question, owner, touches, and status."))

        let blockingResolved = package.blockers.filter { $0.isBuildBlocking }.allSatisfy { blocker in
            blocker.status == .resolved || (blocker.status == .deferredBlocking && blocker.blockedScopeMovedOutOfWillBuild)
        }
        checks.append(check(15, "Build-blocking blockers resolved", blockingResolved, "Build-blocking blockers must be resolved or moved out of Will Build via deferred_blocking."))

        let noRelabelByStatus = !package.blockers.contains { blocker in
            blocker.isBuildBlocking && blocker.status == .deferredNonBlocking
        }
        checks.append(check(16, "No non-blocking relabel on build-blocking blockers", noRelabelByStatus, "Build-blocking blockers cannot be deferred_non_blocking."))

        let deferredNonBlockingRule = !package.blockers.contains { $0.status == .deferredNonBlocking && $0.isBuildBlocking }
        checks.append(check(17, "deferred_non_blocking validity", deferredNonBlockingRule, "deferred_non_blocking is invalid for build-blocking touches."))

        let deferredBlockingRule = !package.blockers.contains { blocker in
            blocker.status == .deferredBlocking && !blocker.blockedScopeMovedOutOfWillBuild
        }
        checks.append(check(18, "deferred_blocking validity", deferredBlockingRule, "deferred_blocking requires moving blocked scope out of Will Build."))

        let provenanceKeys = Set(package.provenance.map { $0.key })
        let minimumKeys = Set(package.minimumProvenanceKeys())
        let provenanceCoverage = minimumKeys.isSubset(of: provenanceKeys)
        checks.append(check(19, "Provenance minimum set complete", provenanceCoverage, "Missing required provenance entries for lock."))

        checks.append(check(20, "Final lock confirmation provided", package.finalLockConfirmation, "Decision owner must explicitly confirm lock scope."))

        return LockGateResult(checks: checks)
    }

    private static func check(_ number: Int, _ title: String, _ passed: Bool, _ detail: String) -> LockGateCheck {
        LockGateCheck(number: number, title: title, passed: passed, detail: detail)
    }

    private static func trim(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func normalize(_ value: String) -> String {
        trim(value).lowercased()
    }

    private static func isCapabilityStatement(_ value: String) -> Bool {
        let words = value.split { $0.isWhitespace }
        return words.count >= 2
    }
}
