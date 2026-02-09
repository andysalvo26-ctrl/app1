# ShipFirst v1 Canonical Build Package Schema + Deterministic LockGate

This is the canonical Stage 1 spec for v1.

## Terms (v1)
- Approved assumption: a system-suggested statement that is explicitly accepted by the user.
- Build-blocking blocker: any blocker that touches a must-have, required integration, acceptance check, compliance/risk constraint, or a core flow success/failure definition.
- Integration-critical path: any flow path that calls an integration, depends on integration-fetched data, or writes data that must sync to an integration.
- Capability statement: a plain-language `verb + object` action (for example, "can create invoices").
- Blocker status values: `open`, `resolved`, `deferred_non_blocking`, `deferred_blocking`.
- Provenance record: source label plus citation to exact user input (or approved assumption) used to justify a field.

## Canonical Build Package Schema (v1 minimum)

### A) Package control
Required fields: `package_id`, `mode` (`Speedrun` or `Foundry`), `version`, `decision_owner`, `status` (`draft` or `locked`), timestamps.
Must be user-stated: `decision_owner` authority.
Can be assumed: IDs, timestamps, version increments.

### B) Product identity + role model
Required fields: `platform` (`iOS` or `Web`), `app_name`, `company_name`, `logo_choice` (`uploaded` or `placeholder`), `user_roles[]`.
Each `user_roles[]` item must include `role_name` and `capabilities[]` written as capability statements.
Capability minimum: at least 3 capabilities per role; for single-role apps, 5 to 8 capabilities.
Must be user-stated: `platform`, `app_name`, non-empty `user_roles[]` with capabilities.
Can be assumed: placeholder logo styling details only if labeled and editable.

### C) Outcome + scope boundary
Required fields: `primary_outcome`, `must_haves[]` (non-empty), `exclusions[]` (non-empty), optional `deferred_items[]`.
Must be user-stated: `primary_outcome`, `must_haves[]`, `exclusions[]`.
Can be assumed: low-impact decomposition of must-haves, labeled as assumptions.

### D) Core flows
Required fields per flow: `flow_name`, `actor_role`, `trigger`, `main_steps`, `success_definition`, `failure_definition`.
Rule: every `actor_role` must exist in `user_roles[]`.
Must be user-stated: flow intent, trigger, success and failure definitions.
Can be assumed: low-impact sequencing details, labeled as assumptions.

### E) Data needs
Required fields: `data_objects[]` (non-empty), required fields per object, object relationships, ownership/visibility notes.
Must be user-stated: business-critical objects and critical fields.
Can be assumed: technical housekeeping fields (for example IDs/timestamps), labeled.

### F) Required integrations
Required fields: explicit `required_integrations[]` list or explicit `none`.
Each integration item: `integration_name`, `purpose`, `direction` (`read`/`write`/`both`), `criticality`.
Must be user-stated: whether integration is required, plus business purpose.
Can be assumed: provider-level implementation detail only when low-impact and labeled.

### G) Constraints + risk/compliance
Required fields: hard constraints for timeline, budget, risk/compliance obligations, and runtime acknowledgment (managed hosting model in v1, no BYO cloud/keys).
Must be user-stated: hard constraints and compliance/risk obligations.
Can be assumed: soft preferences that do not affect lock-critical decisions.

### H) Acceptance checks
Required fields: acceptance checks for each must-have and each required integration-critical path.
For each required integration-critical path, checks must include both the integration happy path and at least one integration failure-mode path.
Each check: mapped item, pass condition, fail condition.
Must be user-stated: business meaning of pass/fail.
Can be assumed: test phrasing format only.

### I) Assumptions + blockers register
Required fields: `assumptions[]` with `impact_level` and `approval_status`; `blockers[]` with `question`, `touches[]`, `owner`, `status`.
Allowed blocker statuses: `open`, `resolved`, `deferred_non_blocking`, `deferred_blocking`.
Build-blocking classification is deterministic from `touches[]` and the definition above.
`deferred_non_blocking` is invalid for any blocker touching a build-blocking item.
`deferred_blocking` is allowed only when blocked scope is moved out of "Will Build."
Must be user-stated: approval/rejection of high-impact assumptions, blocker owner.
Can be assumed: none for blocker status or blocker class.

### J) Provenance + evidence
Required fields: provenance record on lock-minimum set items with `source_type` (`user_stated`, `approved_assumption`, `unknown`), `source_ref`, and update metadata.
Rule: raw user evidence remains immutable; derived artifacts must cite source evidence.
Must be user-stated: original evidence for user-stated items.
Can be assumed: none.

## Lock-eligible (v1)
A package is lock-eligible only when lock-critical data is complete, all build-blocking blockers are resolved, high-impact assumptions are explicitly approved/rejected, and provenance minimum coverage is satisfied.

## Deterministic LockGate Checklist (PASS/FAIL)
1. `decision_owner` is set and has confirmed lock authority.
2. `platform`, `app_name`, and `company_name` are present.
3. `user_roles[]` is non-empty; each role has `role_name` and non-empty `capabilities[]` written as capability statements.
4. Capability minimum is satisfied: at least 3 capabilities per role, and if exactly one role exists it has 5 to 8 capabilities.
5. `primary_outcome` is present.
6. `must_haves[]` and `exclusions[]` are both non-empty.
7. Core flows are non-empty; each flow has `actor_role`, `trigger`, `success_definition`, `failure_definition`.
8. Every core flow `actor_role` exists in `user_roles[]`.
9. Required integrations are explicit (`required_integrations[]` populated or explicit `none`); each required integration has `purpose` and `criticality`.
10. Hard constraints are explicit (timeline, budget, risk/compliance obligations).
11. Acceptance checks exist for every must-have and every required integration-critical path.
12. For each required integration-critical path, acceptance checks include the happy path and at least one integration failure-mode path.
13. High-impact assumptions touching lock-critical items have no pending approval status.
14. Every blocker has `touches[]`, `owner`, and `status` recorded, and `status` is one of: `open`, `resolved`, `deferred_non_blocking`, `deferred_blocking`.
15. Build-blocking blockers (deterministically defined by `touches[]`) are all resolved.
16. A blocker cannot be treated as non-blocking when `touches[]` includes any must-have, required integration, acceptance check, risk/compliance constraint, or core flow success/failure definition.
17. `deferred_non_blocking` is invalid when blocker `touches[]` any build-blocking item.
18. `deferred_blocking` is valid only if blocked scope has been moved out of "Will Build."
19. Provenance minimum set is complete for LockGate PASS: `primary_outcome`; each must-have and exclusion; each core flow actor_role/trigger/success_definition/failure_definition; each required integration purpose/criticality; hard constraints; each acceptance check; each high-impact assumption approval; each blocker question/owner/status.
20. Final lock confirmation is explicitly accepted by decision owner: scope, core flows, required integrations, acceptance checks, and blocker status are locked.

LockGate result is PASS only if all checks pass; otherwise FAIL and build cannot start.

## Why these patches
These changes close three paths to fake certainty: role ambiguity, blocker relabeling, and undefined provenance denominator. The role model now requires explicit role capability statements and binds each flow actor to a declared role, which prevents hidden authorization assumptions. Build-blocking is now computed from touched lock-critical artifacts, so teams cannot bypass unresolved core risk by renaming blockers. Provenance now has a deterministic minimum set for LockGate PASS, keeping traceability enforceable in v1 instead of aspirational. Together these patches preserve the trust contract: no silent high-impact assumptions, no lock without evidence, and no build start before lock-critical decisions are explicit.
