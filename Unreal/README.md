# Kurdish Life — Unreal Engine 5.4 starter

This folder is a **source-code starter**, not a finished game or a ready-to-run packaged build. It provides a third-person C++ character, a visible primitive preview body, a procedural Sulaymaniyah-inspired city greybox actor, a placeholder arcade vehicle pawn, and a small jobs/missions/money component.

## What is in the repository

- **Project/build files:** `KurdishLife.uproject`, Game and Editor targets, and the `KurdishLife` module.
- **Third-person character:** camera boom and follow camera; WASD movement, mouse look and Shift sprint. The legacy input config also maps a standard gamepad's left stick to movement, right stick to camera look, and left-stick click to sprint. Controller mappings are source configuration and still need testing with a connected controller. The character now has a simple static low-poly preview body made from Unreal's built-in cube and sphere meshes, so it is visible without importing art assets. It is only a visual proxy: it has no skeletal rig, face, clothing, or walk animation.
- **City greybox:** add `KurdishLifeCityBuilder` to a level to generate a road grid, raised sidewalks, simple streetlights and placeholder building blocks. Block count, spacing, seed, building count and building height are editable on the actor. Road widths, sidewalk offsets and building placement margins now scale with block spacing so smaller and larger grid settings stay more consistent. Toggle ground, sidewalks and streetlights independently.
- **City materials:** assign project Material assets to the actor's `City|Materials` fields (Ground, Road, Sidewalk, Building, Street Light Pole and Street Light Head). The builder applies each optional material to its matching instanced mesh. Empty fields use the engine's default material; no finished material pack is supplied.
- **Vehicle:** `KurdishLifeVehiclePawn` is a placeholder arcade car pawn. Place it in a level and possess it through a PlayerController or Blueprint. Keyboard mappings are included: `VehicleThrottle` (W forward, S reverse), `VehicleSteer` (D right, A left), and `VehicleBrake` (Space). A standard gamepad uses the right trigger for forward throttle, left trigger for reverse, left stick for steering and left shoulder for brake. Acceleration is applied using `DeltaSeconds`, steering reverses with reverse travel, and throttle/steering values are clamped. The `Vehicle|Handling` properties in the pawn's Details panel let you tune maximum forward/reverse speed, forward/reverse acceleration, brake response, coasting response and steering rate without editing C++. The vehicle also binds the existing `Turn` and `LookUp` axes to its follow camera, so mouse movement and a gamepad's right stick can look around while driving. A blocking hit stops speed and latches throttle off until the throttle axis returns to zero (release W/S or the triggers), preventing a held input from repeatedly pushing into a wall; release and press again to retry. Releasing possession clears throttle, steering, braking and speed so the unpossessed placeholder cannot continue driving from stale input. It still has placeholder geometry—not realistic wheels, suspension, traffic AI, or player enter/exit interaction.
- **Life progression:** add `KurdishLifeProgressionComponent` to a character or other actor. It starts with 500 in-game money and exposes Blueprint-callable functions for spending/earning money, starting/finishing one job, and accepting/completing one mission. UI and save-game persistence are not included.
- **Graphics settings:** Lumen global illumination/reflections, TSR anti-aliasing, Virtual Shadow Maps and a high-quality scalability profile are configured. These are renderer settings only; they do not create realistic art assets or guarantee a high frame rate. Lower scalability on weaker hardware.

## Requirements

- Windows 10/11 64-bit.
- **Unreal Engine 5.4** (the project explicitly sets `EngineAssociation` to `5.4`).
- **Visual Studio 2022 17.4 or later within the VS 2022 release family** with both **Desktop development with C++** and **Game development with C++** workloads, including a Windows SDK **10.0.18362 or newer**. Epic’s compatibility table lists VS 2022 17.4+ for UE 5.4 and recommends 17.8; it explicitly marks Visual Studio 2026 as **not supported** for UE 5.4. Do not assume that a newer Visual Studio major version is compatible. Use the MSVC toolset supported by the installed UE 5.4 build. See [Epic’s Visual Studio compatibility table](https://dev.epicgames.com/documentation/unreal-engine/setting-up-visual-studio-development-environment-for-cplusplus-projects-in-unreal-engine?lang=en-US#version-compatibility) and the [UE 5.4 release notes](https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-4-release-notes?application_version=5.4).
- Enough disk space for Unreal Engine, Visual Studio and generated intermediate/build files.

This repository does not contain a prebuilt executable, an iOS/Android package, a saved Unreal level, or a complete Content asset library.

## Build the editor target on Windows

1. Clone or download the repository and keep the `Unreal/` folder structure intact.
2. Install Unreal Engine 5.4 and Visual Studio 2022 with the **Game development with C++** workload and a Windows SDK.
3. From the repository root, run the helper script in PowerShell:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Unreal\BuildEditor-Windows.ps1 -EngineRoot "C:\Program Files\Epic Games\UE_5.4"
   ```

   Before invoking Unreal Build Tool, the script parses the `.uproject` JSON, checks that `EngineAssociation` is `5.4`, checks for exactly one `KurdishLife` Runtime module, and verifies that the Game/Editor targets plus every current module header/source file, `Config/DefaultEngine.ini`, and `Config/DefaultInput.ini` exist. It also checks that `DefaultEngine.ini` selects `/Script/KurdishLife.KurdishLifeGameModeBase` and that the C++ GameMode assigns `AKurdishLifeCharacter` as its default pawn. Finally, it scans the character and vehicle C++ files for legacy `BindAxis`/`BindAction` names and requires each axis name to have a concrete `+AxisMappings` entry and each action name to have a concrete `+ActionMappings` entry containing a `Key=` assignment in `DefaultInput.ini` (an `AxisConfig` dead-zone entry alone does not count); it also checks that every member function referenced by an input binding is declared in the matching C++ header and has a matching class-qualified definition in the corresponding C++ source file. It then checks that the Unreal Build Tool files exist, verifies that the selected engine reports version 5.4, and asks Unreal Build Tool to compile `KurdishLifeEditor` for `Win64 Development`. These preflight checks validate project structure and input-name consistency only; they do **not** prove that the C++ code compiles or that a physical controller works. The same source checks can run without an Unreal installation by passing `-PreflightOnly`; a Windows GitHub Actions workflow runs that mode when Unreal source or the workflow changes. If Unreal is installed elsewhere, pass its installation root with `-EngineRoot`. You can also set `UE_5_4_ROOT` and omit that parameter. This builds the editor C++ target; it does **not** create a packaged game or a saved level.
4. When the build succeeds, open `Unreal/KurdishLife.uproject` in Unreal Editor and follow **Make a first playable editor preview** below.

If you prefer Visual Studio, right-click `Unreal/KurdishLife.uproject`, choose **Generate Visual Studio project files**, open the generated `.sln`, select **Development Editor** and **Win64**, and build `KurdishLifeEditor`. Then open the `.uproject` in Unreal Editor. If the editor asks to rebuild the module, complete the C++ build first.

## Make a first playable editor preview

No `.umap` level is committed yet, so create a small test map in the editor:

1. Create a new **Basic** level and save it as `Content/Maps/KurdishLifePreview.umap` (create the `Maps` folder if needed).
2. Add a **PlayerStart** near the origin, with its base above the ground.
3. Add one **KurdishLifeCityBuilder** actor at the world origin. Start with its defaults; the actor generates a compact grid of placeholder blocks, roads, sidewalks and streetlights in its construction script.
4. Add a **Directional Light** (Movable), **Sky Atmosphere**, **Sky Light** and a subtle **Exponential Height Fog**. If you use a Post Process Volume, enable **Infinite Extent (Unbound)** and keep exposure on Auto initially.
5. Press **Play**. The configured `KurdishLifeGameModeBase` spawns the C++ third-person character; use **W/A/S/D** to move, mouse to look and **Left Shift** to sprint. The simple geometric body is a temporary visibility proxy, not the final Aras character.
6. Save the level. Reopen it later to repeat the preview. Adjust the city builder's editable settings in the Details panel to change the block layout and building variation.

### Optional vehicle check

Place a `KurdishLifeVehiclePawn` in the level and set up possession from a PlayerController or Blueprint before pressing Play. When possessed, W/S throttle, A/D steer and Space brake; a standard gamepad uses the right/left triggers for forward/reverse, left stick for steering and left shoulder for brake. In the pawn's Details panel, expand **Vehicle | Handling** to tune the forward/reverse speed limits, acceleration, braking/coasting response and steering rate. These values are exposed for iteration; the pawn remains a simple kinematic placeholder, not a physics vehicle. Verify the feel at more than one frame rate and test collision against the city blocks. After a blocking hit, release throttle fully before pressing it again; the pawn intentionally latches drive input off until that release. Reverse steering follows the direction of travel. When possession is removed, the pawn clears its input and speed state; verify this with the actual possession/exit Blueprint. The current starter does **not** automatically spawn, enter, exit or possess the car; this is a separate setup task.

## Lighting and material iteration

- Assign simple project materials to the city builder's `City|Materials` fields. Start with visibly different ground, road, sidewalk and building materials; replace them with authored PBR materials later.
- For a movable sun, enable **Atmosphere Sun Light** if a Sky Atmosphere is present.
- Build the sky first, then use the Sky Light's **Recapture** control if the scene does not update automatically.
- Tune exposure, contrast and bloom only after daylight, road width and building readability look correct.

## Controls

| Context | Input | Action |
|---|---|---|
| Character | W / S | Move forward / backward |
| Character | A / D | Move left / right |
| Character | Mouse | Rotate camera |
| Character | Left Shift / gamepad left-stick click | Sprint |
| Character | Gamepad left stick | Move |
| Character | Gamepad right stick | Rotate camera |

| Vehicle (when possessed) | W / S | Throttle / reverse |
| Vehicle (when possessed) | A / D | Steer |
| Vehicle (when possessed) | Space / gamepad left shoulder | Brake |
| Vehicle (when possessed) | Gamepad right / left trigger | Throttle / reverse |
| Vehicle (when possessed) | Gamepad left stick | Steer |
| Vehicle (when possessed) | Mouse / gamepad right stick | Rotate follow camera |




### Economy affordability check

The progression component exposes `CanAfford(int32 Amount)` as a Blueprint-pure query. It returns true only for a positive cost that the current wallet can cover; it does not change the balance or broadcast a money event. Use it to enable/disable purchase or service prompts, but still call `SpendMoney` when the player confirms because the spend function remains the authoritative check. This helper is source-reviewed only and still needs an Unreal 5.4 compile and Blueprint/PIE test.

## Honest status and next work

The current milestone is a **source-only Unreal starter** with a visible primitive character proxy and a procedural city greybox generator. It is not GTA-scale, and this repository has not been compiled or opened in Unreal in this environment. No screenshot, rendered level, executable, Windows package, or iOS/Android build has been produced or verified.

Source review on 2026-11-16: the city builder's generated-component cleanup loop was changed to iterate its `TObjectPtr` array directly, avoiding pointer-deduction ambiguity. On 2026-11-17, the greybox road/sidewalk widths and building placement margins were made proportional to block spacing to reduce street-edge overlap when the grid size is adjusted. On 2026-11-18, vehicle throttle was changed from per-input-callback acceleration to `DeltaSeconds`-scaled acceleration, input values were clamped, and reverse steering was made to follow travel direction. These are source-level changes only; they still need a Development Editor build and in-editor driving checks in Unreal Engine 5.4. On 2026-11-19, progression rewards were changed to saturate at the maximum signed 32-bit wallet balance and the money-change event now reports only the amount actually credited, avoiding integer overflow from unusually large rewards. On 2026-11-20, the vehicle pawn was updated to clear its control and speed state when it is unpossessed; verify the callback and the intended enter/exit flow in the editor. On 2026-11-21, the placeholder vehicle's handling values were exposed in the Details panel so the speed limits, acceleration, brake/coast response and steering rate can be tuned per placed pawn; these settings still need in-editor validation. On 2026-11-22, a Windows PowerShell helper was added to validate the selected Unreal installation is 5.4 and invoke the Development Editor build; the script itself has not been run in this environment. On 2026-11-23, the helper gained source-only preflight checks for valid project JSON, exactly one expected Runtime module, and the required Game/Editor target and module build files. Those checks have not been executed in Windows PowerShell here and do not replace an Unreal build. On 2026-11-24, the legacy input config gained standard gamepad mappings for third-person movement/look/sprint and placeholder vehicle throttle/steering/braking; verify axis direction, trigger behavior, dead zones and button recognition with the actual controller in Unreal Editor. On 2026-11-25, the Windows build helper gained a `-PreflightOnly` mode, an explicit project EngineAssociation check and checks for all current module source/header files; a Windows GitHub Actions workflow now runs this source-layout preflight on Unreal-related changes. This workflow does not install Unreal Engine or compile C++. Its first run exposed a missing closing parenthesis in the helper's required-file array; that typo was corrected in commit [`a8012cc`](https://github.com/bahandabas6-afk/kurdish-life-game/commit/a8012cc9eb6be9074bd68c7d9dd0d510856e90ee). The corrected source preflight passed in [GitHub Actions run 45667243219](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/45667243219) and [run 45667325020](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/45667325020); these confirm only PowerShell execution, project descriptor checks and required-file presence, not C++ compilation or Unreal Editor behavior. On 2026-11-26, the preflight was extended to compare every legacy `BindAxis`/`BindAction` name in the character and vehicle C++ sources with the matching axis/action declaration in `DefaultInput.ini`. A previous Windows GitHub Actions source-preflight run for commit `317cb0e` passed in [run 46045087387](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/46045087387). That job executed the PowerShell `-PreflightOnly` check, including project descriptor, required-file and input-name consistency checks; it did not invoke UnrealBuildTool, compile C++, launch Unreal Editor or test a physical controller. On 2026-11-28, the preflight was extended to verify the default GameMode setting and its C++ third-person pawn assignment. This check passed on Windows PowerShell in [run 46169980113](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/46169980113) for script commit `5d33436`. The log confirms that project descriptor, required-file, input-name and third-person GameMode wiring checks passed; it also explicitly confirms that Unreal installation detection and C++ compilation were not checked. Verify actual pawn spawning, camera behavior and the preview level in Unreal Editor. On 2026-11-29, the placeholder vehicle was updated to bind the existing `Turn` and `LookUp` axes to controller yaw/pitch input, allowing mouse or gamepad right-stick camera look while the vehicle is possessed. This is a source-level input addition only; confirm camera direction, pitch limits and controller feel in Unreal Editor with a real mouse/gamepad.

On 2026-12-01, the Windows source preflight was extended to verify that every member function referenced by a legacy `BindAxis`/`BindAction` call is declared in the matching character or vehicle header. This catches a class of input-handler declaration mismatches before an Unreal build, but remains a text-level check; it does not prove C++ compilation or runtime input behavior. On 2026-12-02, the preflight was tightened so each C++ input binding must match an actual `+AxisMappings` or `+ActionMappings` entry with a `Key=` assignment; an `AxisConfig` dead-zone declaration alone no longer satisfies the check. The concrete-mapping check passed in Windows GitHub Actions run [46933391765](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/46933391765) for script commit `18ce2a6`, and the README revision also passed in [run 46933397442](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/46933397442). Both jobs ran only `-PreflightOnly`; they did not invoke UnrealBuildTool or compile C++. This remains a static configuration check and does not verify axis direction, physical controller behavior, C++ compilation or runtime input.

Still required for a convincing demo: compile and editor verification on Windows; save and review the first `.umap`; custom Aras character mesh, rig and animation; authored Sulaymaniyah buildings, roads, signs and materials; reliable vehicle possession/entry/exit; NPCs and traffic; job/mission UI and save persistence; audio; and mobile touch controls plus platform-specific packaging and testing.

## Repository

[Open the Unreal starter folder on GitHub](https://github.com/bahandabas6-afk/kurdish-life-game/tree/main/Unreal)


### 2026-12-03 source update

Job and mission names are trimmed at both ends before they become active tasks. Empty or whitespace-only names are rejected, and the cleaned name is stored and broadcast. This is a source-level input validation improvement; it has not yet been compiled or exercised in Unreal Editor. The repository still has no committed `.umap` preview level or packaged build.

### 2026-12-04 source review

The latest repository commits on 2026-12-03 trim job and mission names and reject empty or whitespace-only task names before activation. The implementation stores and broadcasts the trimmed value. This review also confirmed that the Windows source-preflight workflow is configured at `.github/workflows/unreal-source-preflight.yml`; it runs the PowerShell `-PreflightOnly` mode on Unreal-related changes and does not install Unreal Engine or compile C++. The progression change has been confirmed in repository source, but no new C++ build, Unreal Editor session, packaged preview, or device test was performed for this update. The next meaningful milestone remains a Windows Unreal Engine 5.4 Development Editor build followed by creating and saving `Content/Maps/KurdishLifePreview.umap` in the editor.

### 2026-12-05 repository and CI review

The latest repository review found the progression component still rejects blank job/mission names, trims accepted names, and saturates wallet rewards at `MAX_int32`; `SpendMoney` rejects non-positive amounts and insufficient balances. The Windows workflow remains a **source preflight only** (`-PreflightOnly`), not an UnrealBuildTool build. The combined commit-status endpoint returned no status entries for the latest reviewed commit `1d7f04d8ff69870a936820ae4c7a545ad3858f4b`, so this review does not claim a new passing workflow run. No C++ change was made in this review because the inspected progression paths did not reveal a safe, isolated defect to change without compiling and exercising the component. The next meaningful validation is still a Windows Unreal Engine 5.4 Development Editor build, followed by creating and saving `Content/Maps/KurdishLifePreview.umap` and testing the character, city builder, vehicle possession/camera, and progression events in the editor.


### 2026-12-06 preview readiness review

The latest review inspected the default-branch Unreal directory, the 12 most recent commits, the current build helper, project descriptor, GameMode, input config, character/vehicle headers, city-builder header and progression implementation. The source tree still describes a UE 5.4 C++ starter; there is no committed `Content/Maps/KurdishLifePreview.umap` and no verified editor build or packaged preview. The latest commit is a documentation review; no new C++ change was made because the inspected progression paths already validate blank task names and bound wallet rewards, while meaningful next-step validation requires an actual UE 5.4 Windows build/editor session.

A hands-on Windows setup, build, first-level creation and in-editor test checklist is now available in [PREVIEW_CHECKLIST.md](PREVIEW_CHECKLIST.md). GitHub Actions source-preflight checks must not be described as a C++ build or playable test. The next milestone is to run the documented UE 5.4 Development Editor build, create/save/reopen the first preview map, and test character, city builder, vehicle inputs and progression in PIE.


### 2026-12-07 CI and setup clarification

The latest default-branch commit reviewed for this update is `d72ed4b35c7c61093004b2f5ff2eefdad31f6ca4`. Its Windows **Unreal source preflight** workflow completed successfully in [run 47678621565](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/47678621565); the repository's Jekyll site workflow also completed successfully in [run 47678621537](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/47678621537). The Unreal job runs the PowerShell `-PreflightOnly` checks. It does **not** install or launch Unreal Engine, invoke UnrealBuildTool, compile C++, create a map, or test gameplay. The Visual Studio requirements above now match the two workloads listed in the hands-on checklist.

The next proof milestone remains a real Unreal Engine 5.4 **Win64 Development Editor** build on Windows, followed by creating, saving and reopening `Content/Maps/KurdishLifePreview.umap` and testing the character, city greybox, vehicle possession/camera and progression in Play In Editor. No new playable build or map is claimed by this documentation update.

### 2026-12-09 wallet affordability review

The latest default-branch source review inspected the 12 most recent commits, the Unreal project directory, the preview checklist, build helper, workflow definition, and the progression component. The latest source change adds a Blueprint-pure `CanAfford(int32 Amount)` query. It returns true only when the requested amount is positive and the current wallet covers it; it is read-only and does not broadcast a money event. Purchase flows should still call `SpendMoney` after confirmation because that function performs the authoritative balance check and deduction.

The Windows Unreal source-preflight workflow completed successfully for commit `070c1c10539fc2e267ac8a364b6ab77b1e74ef5a` in [run 48120356090](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/48120356090). The job executes `BuildEditor-Windows.ps1 -PreflightOnly`; it checks project/source layout and configuration only. It does **not** invoke UnrealBuildTool, compile C++, create a level, or test Blueprint behavior. The Jekyll documentation workflow also completed successfully in [run 48120356304](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/48120356304), which is separate from Unreal validation.

No C++ change was made in this review: the inspected affordability implementation is small and internally consistent, while meaningful verification requires an Unreal Engine 5.4 Windows Development Editor build and a Blueprint/PIE test covering positive cost, zero/negative cost, exact balance, insufficient balance, and confirming that the query does not mutate the wallet. The next major preview milestone remains creating, saving and reopening `Content/Maps/KurdishLifePreview.umap`, then testing character spawn, city greybox generation, vehicle possession/camera, and progression in the editor. No compiled build, playable session, packaged game, or mobile build is claimed.


### 2026-12-11 vehicle greybox collision response

The placeholder vehicle now sweeps its body during each movement step and clears its speed and throttle input when that sweep reports a blocking hit. This prevents the simple kinematic pawn from continuing to accumulate drive speed while held against a blocking object. It is not a full vehicle physics/collision solution: verify the body collision profile, blocking channels, obstacle response, slopes and repeated contact behavior in Unreal Engine 5.4 PIE. This source change has not been compiled or editor-tested in this environment. The next proof milestone remains a Win64 Development Editor build and a saved/reopened Content/Maps/KurdishLifePreview.umap; no playable or packaged build is claimed.


### 2026-12-12 vehicle collision source review

The latest review inspected the 12 most recent commits, the current vehicle pawn source/header, character source, input configuration, Windows build helper, preview checklist, and this README. The latest vehicle change uses a swept actor move and clears speed/throttle when the sweep reports a blocking hit. The commit diff was reviewed. The associated Windows Unreal source-preflight workflow completed successfully for commit `46295382803ec112291ded902ef1b042f8942952` in [run 48840333475](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/48840333475); the separate Jekyll site workflow completed in [run 48840333462](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/48840333462). The Unreal workflow is still source preflight only: it does not invoke UnrealBuildTool or compile C++.

No vehicle C++ edit was made in this review. The collision response depends on the root mesh collision settings and blocking channels, which cannot be confirmed from source alone; changing it without an Unreal Engine 5.4 PIE test could hide rather than fix a collision setup problem. Next validation: compile the Win64 Development Editor target, then test the pawn against blocking walls and city blocks at multiple approach speeds, including continued throttle input, reverse, steering at contact, and possession removal. Also create, save and reopen `Content/Maps/KurdishLifePreview.umap`. No compiled build, editor play session, packaged game or mobile build is claimed.


### 2026-12-13 build-readiness review

The Windows preflight's required-file list now explicitly includes `Source/KurdishLife/KurdishLifeGameModeBase.cpp`. The script reads this implementation later to verify the default pawn assignment, so checking it in the common required-file loop makes a missing GameMode implementation fail with the same clear missing-file diagnostic as the other required module sources. This is a source-level guard improvement only; the PowerShell script has not been executed in this environment. The latest source review also reconfirmed that the vehicle is a kinematic placeholder using a swept actor move, not a physics vehicle, and that no saved `Content/Maps/KurdishLifePreview.umap` is present in the documented starter workflow. Next validation remains Windows PowerShell preflight, a UE 5.4 Win64 Development Editor build, then creation/reopen and PIE testing of the preview level. No C++ compilation, editor play session, packaged build or mobile build is claimed.

### 2026-12-15 vehicle regression coverage

Added [VEHICLE_TEST_MATRIX.md](VEHICLE_TEST_MATRIX.md), a manual Play In Editor regression matrix for acceleration, reverse, steering, braking, coasting, blocking collision, throttle-release re-arming, possession removal/re-entry, camera input and frame-rate variation. All cases are explicitly marked **Not run** until tested in Unreal Engine 5.4. The matrix also clarifies that this is a kinematic swept-movement placeholder, not a Chaos/Wheeled Vehicle, and that collision depends on the placed mesh's collision preset and the obstacle's blocking channels.

This is documentation/test-planning only. It does not establish that the vehicle compiles or behaves correctly. The next required evidence remains a Win64 Development Editor build and execution of the matrix in PIE, plus creation/save/reopen of `Content/Maps/KurdishLifePreview.umap`. No playable or packaged build is claimed.


### 2026-12-16 preview evidence workflow

Added [PREVIEW_EVIDENCE_TEMPLATE.md](PREVIEW_EVIDENCE_TEMPLATE.md), a fill-in record for the exact repository commit, Windows/Unreal versions, source-preflight output, Win64 Development Editor build log, saved-and-reopened preview map, and individual PIE checks. It separates source-preflight success from a real UnrealBuildTool compile and from editor/gameplay verification, so future preview claims can be tied to inspectable evidence.

This is a documentation-only addition. No C++ was changed, and no Unreal installation, Windows editor build, saved `.umap`, PIE session, screenshot, executable, or mobile package was produced or verified in this environment. The next meaningful milestone remains a real UE 5.4 Win64 Development Editor build, followed by creating/reopening `Content/Maps/KurdishLifePreview.umap` and recording the applicable checks in the evidence template.

On 2026-12-17, the placeholder vehicle root mesh was explicitly assigned the `BlockAll` collision profile with query-only collision and overlap generation disabled. This makes the intended swept `AddActorLocalOffset` blocking query explicit instead of relying on the engine asset's default collision preset. It remains unverified in Unreal Editor: confirm the built-in cube has usable simple collision, verify the vehicle stops against the city greybox, and check that the city builder's generated mesh components block the vehicle. This source change is not a C++ build or PIE test.


### 2026-12-18 city/vehicle collision verification

The vehicle's `BlockAll` query collision only produces the intended result when the level's generated city geometry also has usable collision. The vehicle matrix now includes separate checks for blocking generated building instances, road clearance at the vehicle spawn point, and character traversal across road/sidewalk boundaries. Treat these as manual Unreal Engine 5.4 PIE checks: the source preflight cannot inspect collision cooked from engine basic-shape assets or verify the generated instanced-mesh component responses. If a test fails, inspect the placed/generated component's collision preset and the obstacle channel response in the editor before changing movement code. All new matrix rows remain **Not run**; no C++ build or gameplay test is claimed.


### 2026-12-19 generated building collision setup

The city builder now explicitly assigns its generated building instanced-mesh component the `BlockAll` collision profile and enables `QueryAndPhysics` collision before adding building instances. This is intended to make the greybox buildings block the vehicle pawn's swept query instead of relying on an implicit component default. It does not establish that every generated instance blocks in practice: verify the built-in cube's simple collision, the instanced component's effective collision settings, vehicle contact at multiple approach angles, and character traversal in Unreal Engine 5.4 PIE. Road, ground, sidewalk and streetlight collision behavior has not been changed by this update. The source change has not been compiled or editor-tested here. The next proof milestone remains a Win64 Development Editor build, followed by creating/saving/reopening `Content/Maps/KurdishLifePreview.umap` and running the vehicle/city checks in [VEHICLE_TEST_MATRIX.md](VEHICLE_TEST_MATRIX.md). No playable or packaged build is claimed.


### 2026-12-20 vehicle/city collision preflight

The Windows source preflight now checks that the vehicle body retains its explicit `BlockAll` profile and `QueryOnly` collision mode, and that generated city building instances retain `BlockAll` plus `QueryAndPhysics`. These text-level guards help catch accidental removal of the source settings used by the vehicle's swept movement. They do not inspect effective per-instance collision, engine basic-mesh simple collision, collision cooking, or runtime blocking behavior. The checks have not been executed in this environment; run `BuildEditor-Windows.ps1 -PreflightOnly` on Windows, then compile the UE 5.4 Development Editor target and execute the city/vehicle cases in [VEHICLE_TEST_MATRIX.md](VEHICLE_TEST_MATRIX.md) in PIE. No C++ build or gameplay test is claimed.

### 2026-12-21 collision preflight regex correction

A source review found that the four vehicle/city collision checks in `BuildEditor-Windows.ps1` used doubled regex escapes for literal parentheses and whitespace. In PowerShell/.NET regex syntax this would search for literal backslashes rather than reliably matching the C++ statements, so the checks could fail even when the expected collision calls are present. The patterns now use single regex escapes for parentheses and whitespace. This is a source-level script correction only; it has not been executed here. Run `BuildEditor-Windows.ps1 -PreflightOnly` on Windows and confirm the collision checks pass before treating the preflight as validated. It still does not compile C++ or verify collision behavior in Unreal Editor.


### 2026-12-22 CI result and next validation gate

The latest push commit, `422a9b89ee4cb3ec06ce3d9b8fc35d116460f918`, completed both repository workflows successfully: [Unreal source preflight run 50833029136](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/50833029136) and [Jekyll site CI run 50833028965](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/50833028965). The Unreal workflow runs the PowerShell `-PreflightOnly` source checks; this confirms that the workflow's source-level checks passed on that commit, not that UnrealBuildTool compiled the C++ module or that a Windows editor build exists.

The current starter still has no committed `Content/Maps/KurdishLifePreview.umap` and no packaged game. The next proof gate is to run the full `BuildEditor-Windows.ps1` command on a Windows machine with UE 5.4 and Visual Studio 2022, then create/save/reopen the preview map and execute the character, city and vehicle checks in Unreal Editor. Record the actual build log and PIE results in [PREVIEW_EVIDENCE_TEMPLATE.md](PREVIEW_EVIDENCE_TEMPLATE.md); leave any unperformed checks marked **Not run**. No C++ compilation, editor play session or packaged build is claimed by this CI result.


## Latest repository validation record

- **2026-12-23:** GitHub Actions `Unreal source preflight` completed successfully for commit `3592024cb8431e3323d8cfab3b666cf9918d00ad` (run [51101638665](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/51101638665)). The separate `Jekyll site CI` also completed successfully (run [51101638758](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/51101638758)). These are repository/source checks, not an UnrealBuildTool C++ build, Editor launch, map test, or packaged game test.
- **2026-12-23 source maintenance:** the two collision-preflight source paths in `BuildEditor-Windows.ps1` now use the same single-backslash relative-path style as the required-file list. This is a path-string consistency cleanup; the script has not been executed in this environment.
- **Toolchain note:** Epic’s UE 5.4 release notes list Visual Studio 2022 17.4+ and Windows SDK 10.0.18362+ for Windows. See [UE 5.4 release notes](https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-4-release-notes?application_version=5.4).


## Latest repository validation record

- **2026-12-23:** GitHub Actions `Unreal source preflight` completed successfully for the latest commit `0112da90c3ea7cd16a32a6427d96de761b0a236e` (run [51371007743](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/51371007743)). This run executes the Windows PowerShell `-PreflightOnly` source checks; it does **not** compile the Unreal C++ target, launch the editor, validate a saved map, or package the game.
- **2026-12-24 toolchain clarification:** the currently published Epic compatibility table lists UE 5.4 with Visual Studio 2022 17.4 or later and recommends 17.8; Visual Studio 2026 is marked unsupported for UE 5.4. The requirements above are deliberately scoped to the VS 2022 release family rather than saying simply “or newer.”
- **Preview gate unchanged:** no committed `Content/Maps/KurdishLifePreview.umap`, UnrealBuildTool compile log, PIE evidence, Windows package, or iOS/Android package is present in this repository state. The next real milestone is a UE 5.4 Win64 Development Editor build on a compatible Windows/VS 2022 machine, followed by creating, saving and reopening the preview map and recording actual PIE results in [PREVIEW_EVIDENCE_TEMPLATE.md](PREVIEW_EVIDENCE_TEMPLATE.md).

### 2026-12-25 vehicle rotation collision guard

The placeholder vehicle now sweeps its steering rotation as well as its translational movement. If either sweep reports a blocking hit, the pawn clears speed/throttle and requires the throttle axis to return to zero before drive input is re-armed. This closes a source-level gap where a turning body could otherwise rotate into blocking geometry even though forward movement was swept. This remains uncompiled and unverified in Unreal Engine 5.4: test rotation-in-place at low speed, steering while moving forward/reverse, wall corners, and contact with generated city building instances in PIE. The sweep is still a simple kinematic placeholder response, not vehicle physics.



### 2026-12-26 vehicle re-possession state reset

When the placeholder vehicle is unpossessed, it now also clears the post-collision throttle-release latch along with speed, throttle, steering and braking. This prevents a stale latch from surviving a hand-off of control and unexpectedly ignoring the first throttle input after the pawn is possessed again. This is a source-level state cleanup only; verify possess → collide → unpossess → possess → accelerate in Unreal Engine 5.4 PIE, including keyboard and gamepad input. No compile or gameplay test is claimed.

The current repository head has no reported commit status checks at the time of this update. The public Epic UE 5.4 requirements still list Visual Studio 2022 17.4+ and Windows SDK 10.0.18362+; the UE 5.4 compatibility table recommends VS 2022 17.8 and marks VS 2026 unsupported. See [UE 5.4 release notes](https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-4-release-notes?application_version=5.4) and [Epic's Visual Studio compatibility table](https://dev.epicgames.com/documentation/unreal-engine/setting-up-visual-studio-development-environment-for-cplusplus-projects-in-unreal-engine?lang=en-US#version-compatibility).


### 2026-12-27 vehicle hand-off preflight guard

The Windows preflight now checks the vehicle's UnPossessed() implementation for the superclass call and resets of throttle, steering, braking, speed and the post-collision throttle-release latch. This is a source-pattern regression guard only: it does not compile C++, prove runtime possession behavior, or replace the PIE sequence documented above. Re-run the PowerShell preflight and then verify possess → collide → unpossess → possess → accelerate in Unreal Engine 5.4.


### 2026-12-28 vehicle sweep preflight guard

The Windows source preflight now checks that the vehicle calls swept actor rotation and swept actor translation, captures separate hit results, and handles a blocking hit from either operation. This is a source-pattern regression check only: it does not execute the sweeps, compile C++, or establish that collision behaves correctly in Unreal. Re-run `BuildEditor-Windows.ps1 -PreflightOnly`, then test turning into a wall, driving into a corner, and contact with generated city building instances in Unreal Engine 5.4 PIE.


### 2026-12-29 verified source-preflight result

GitHub Actions run [52323651913](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/52323651913) completed successfully for commit `511020566b4cff678579ae9fdefa748a4b306f98` on 2026-12-28. The `project-preflight` job completed checkout and the `Validate Unreal project descriptor and source layout` step successfully. The separate Jekyll workflow for the same push also completed successfully in [run 52323651886](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/52323651886).

This confirms that the Windows GitHub runner executed `BuildEditor-Windows.ps1 -PreflightOnly` successfully against repository source. It is **not** an UnrealBuildTool C++ compilation, editor launch, saved-map validation, PIE gameplay test, or packaged build. No `Content/Maps/KurdishLifePreview.umap`, Windows game package, or iOS package is established by this run.

Epic's UE 5.4 Windows requirements list Visual Studio 2022 17.4 or later (17.8 recommended) and Windows SDK 10.0.18362 or later. See [UE 5.4 release notes](https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-4-release-notes?application_version=5.4) and [Epic's Visual Studio compatibility table](https://dev.epicgames.com/documentation/unreal-engine/setting-up-visual-studio-development-environment-for-cplusplus-projects-in-unreal-engine?lang=en-US#version-compatibility).

Next proof gate: run the full `BuildEditor-Windows.ps1` command on Windows with UE 5.4 and the compatible VS 2022 toolchain; then create, save and reopen `Content/Maps/KurdishLifePreview.umap`, and record actual character, city and vehicle PIE results in the preview checklist. Keep unperformed checks marked **Not run**.


### 2026-12-30 third-person sprint hand-off reset

The C++ character now overrides `UnPossessed()`, calls the superclass implementation, and restores `MaxWalkSpeed` to `WalkSpeed`. This prevents a sprint speed selected by a held sprint input from carrying over when the character loses possession. The Windows source preflight checks this source-level contract. This is not a runtime proof: compile the UE 5.4 Editor target and test sprint → unpossess while sprint is held → possess again → walk, then verify ordinary sprint press/release still works in PIE.

**Latest validation known before this change:** the Unreal source-preflight and Jekyll workflows both succeeded for the previous repository head on 2026-12-30 (runs 52556819789 and 52556819798). Those runs predate this commit. The current change has not yet been validated by CI, compiled by UnrealBuildTool, or tested in Editor.


### 2026-12-31 character possession preflight correction

A source review found that the character sprint-reset guard in the PowerShell build helper used an over-escaped regex and an over-escaped relative path. In PowerShell, backslashes are literal in quoted strings, so the path could resolve incorrectly and the regex could search for literal backslashes instead of whitespace/parentheses. The guard now uses the same single-backslash relative-path style as the other source paths and standard .NET regex escapes. This is a source-level correction only; it has not been run in Windows PowerShell in this environment. Re-run the Unreal source-preflight workflow and then execute the helper with -PreflightOnly on Windows. A passing preflight still does not compile C++ or prove the sprint/possession behavior in Unreal Editor. The actual UE 5.4 Development Editor build and PIE test remain outstanding.

### 2027-01-01 character sprint preflight operator correction

The GitHub Actions Unreal source-preflight run for commit `5c8304ca538d4e782c4db2e6f6aae16862f5d83d` failed in the `Validate Unreal project descriptor and source layout` step (run [52989503285](https://github.com/bahandabas6-afk/kurdish-life-game/actions/runs/52989503285)). Inspection found that the sprint-reset regex expected `GetCharacterMovement()::MaxWalkSpeed`, while the C++ implementation correctly uses the pointer operator `GetCharacterMovement()->MaxWalkSpeed`. The preflight pattern has been corrected to match the actual C++ expression. This diagnosis is based on comparing the failing guard with the current source; the corrected workflow has not yet run. Re-run the source-preflight workflow, then run the full UE 5.4 Win64 Development Editor build and the sprint possession PIE checks. A source-preflight pass is not a C++ build or gameplay test.


### 2027-01-02 input-handler preflight update

The Windows source preflight now checks both sides of each legacy input-handler reference: the handler must be declared in its matching header and have a class-qualified out-of-line definition in the corresponding `.cpp` file. This is a text-level guard intended to catch missing handler implementations before an Unreal link step; it does not validate C++ syntax, overload resolution, compilation, or runtime input. The change has been committed, but its GitHub Actions run and a real Unreal Engine 5.4 Development Editor build still need verification.
