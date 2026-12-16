# Kurdish Life — preview evidence record

Use this record when a Windows/Unreal 5.4 machine is available. Keep claims tied to artifacts that another person can inspect. Do not mark a step complete from source review or GitHub source-preflight alone.

## Session details

- Date/time and timezone:
- Tester:
- Windows version:
- Unreal Engine version (Help → About Unreal Editor):
- Repository commit SHA:
- GPU / driver:
- Build configuration: Win64 Development Editor

## Build evidence

- [ ] Ran `Unreal/BuildEditor-Windows.ps1 -PreflightOnly`
- [ ] Preflight result: PASS / FAIL (attach full PowerShell output)
- [ ] Ran `Unreal/BuildEditor-Windows.ps1 -EngineRoot "<UE_5.4 path>"`
- [ ] Editor target result: PASS / FAIL (attach full build log)
- Build log location or URL:
- First compiler error, if failed:

A source-preflight pass is not a C++ build pass. Record the two results separately.

## Level evidence

- [ ] Created `Content/Maps/KurdishLifePreview.umap`
- [ ] Saved the level
- [ ] Closed and reopened the level successfully
- [ ] `KurdishLifeCityBuilder` generates ground, roads, sidewalks, buildings and streetlights
- [ ] PlayerStart and GameMode spawn the third-person character
- Map file / artifact link:
- Screenshot from the reopened level:

## Play In Editor evidence

- [ ] WASD movement
- [ ] Mouse camera look
- [ ] Shift sprint and release
- [ ] Gamepad controls (identify controller model)
- [ ] Vehicle throttle, reverse, steering and brake
- [ ] Vehicle blocking collision and throttle-release re-arm
- [ ] Vehicle possession removal clears movement
- [ ] Wallet: positive/zero/negative cost, exact balance and insufficient funds
- [ ] Job/mission start, completion and reward behavior
- PIE recording link:
- Issues observed:

## Claim gate

Only claim **source preflight passed** when the PowerShell preflight output is available.

Only claim **C++ build passed** when the Win64 Development Editor build log shows a successful UnrealBuildTool exit for the recorded commit.

Only claim **preview level saved/reopened** when the `.umap` exists in the project and the reopen check was completed.

Only claim **PIE-tested** for the individual checklist items actually exercised and recorded above.

A packaged Windows or mobile build is a separate milestone and must have its own package artifact and launch test. This starter is not a GTA-scale finished game.
