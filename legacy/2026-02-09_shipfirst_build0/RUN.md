# ShipFirst v1 Run Guide

## Scope in this repo
- Stage 1.5 spec is canonical at `/Users/andysalvo_1/Documents/GitHub/app1/shipfirst_docs/v1_build_package_schema.md`.
- iOS app implementation is at `/Users/andysalvo_1/Documents/GitHub/app1/ios/Baseline`.
- `/Users/andysalvo_1/Documents/GitHub/app1/legacy` is frozen and not part of v1 runtime.

## Build prerequisites
- Xcode installed with iOS Simulator runtimes available.
- A valid Development Team selected in Xcode if you build for device.

## Open and run
1. Open `/Users/andysalvo_1/Documents/GitHub/app1/ios/Baseline/Baseline.xcodeproj` in Xcode.
2. Select scheme `Baseline`.
3. Choose an iOS Simulator destination (for local simulator run).
4. Run (`Cmd+R`).

## CLI build checks
- Project and scheme listing:
  ```bash
  xcodebuild -list -project /Users/andysalvo_1/Documents/GitHub/app1/ios/Baseline/Baseline.xcodeproj
  ```
- Unsigned simulator compile attempt:
  ```bash
  xcodebuild \
    -project /Users/andysalvo_1/Documents/GitHub/app1/ios/Baseline/Baseline.xcodeproj \
    -scheme Baseline \
    -configuration Debug \
    -destination 'generic/platform=iOS Simulator' \
    -derivedDataPath /Users/andysalvo_1/Documents/GitHub/app1/.build/DerivedData \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY='' \
    build
  ```

## Known environment caveat in this Codex session
- Build currently fails in this environment at asset catalog compile with:
  `Assets.xcassets: error: No available simulator runtimes for platform iphonesimulator.`
- This is an environment/runtime availability issue, not a ShipFirst LockGate/spec logic failure.

## What v1 currently supports
- Mode entry: `Creative` and `Foundry`.
- Build Package editing using canonical categories from the spec.
- First-class `Evidence Rail` / provenance records.
- First-class assumptions register with approval state.
- First-class blockers register with lifecycle statuses.
- Deterministic LockGate PASS/FAIL evaluation against lock-critical checks.
- Final lock confirmation gate before status transitions to locked.

## Demo path
1. Launch app and start a package in `Foundry` mode.
2. Enter identity and role model (`platform`, names, `user_roles[]`, capability statements).
3. Add scope (`primary_outcome`, must-haves, exclusions).
4. Define core flows with actor role, trigger, success/failure.
5. Add required integrations and hard constraints.
6. Add acceptance checks (including integration happy + failure-mode checks where required).
7. Review Evidence Rail, assumptions, and blockers.
8. Open LockGate review and resolve FAIL conditions until PASS.
9. Confirm final lock acceptance to set package status to locked.
