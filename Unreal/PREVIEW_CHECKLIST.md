# Kurdish Life — hands-on preview checklist

This is an editor-side checklist for the Unreal Engine 5.4 C++ starter. It is not a packaged demo. Complete the Windows build before treating any editor step as verified.

## Requirements

- Windows 10/11.
- Unreal Engine **5.4** installed.
- Visual Studio 2022 with the **Desktop development with C++** and **Game development with C++** workloads, including the Windows SDK.
- Git, to clone the repository.

## 1. Get the source

Clone the repository and open `Unreal/KurdishLife.uproject` with Unreal Engine 5.4. If Unreal offers to rebuild missing modules, allow it only after confirming the project is using UE 5.4 and the C++ toolchain is installed. If it fails, capture the full build log rather than repeatedly deleting project files.

## 2. Run the source-only preflight

From PowerShell, in the repository:

```powershell
$env:UE_5_4_ROOT = "C:\Program Files\Epic Games\UE_5.4"
.\Unreal\BuildEditor-Windows.ps1 -PreflightOnly
```

This checks the project descriptor, expected source files, legacy input bindings and GameMode-to-character wiring. It does **not** check for an installed engine, compile C++, open the editor, or prove that input works.

## 3. Build the Editor target

Use the installed UE 5.4 path (adjust it if installed elsewhere):

```powershell
.\Unreal\BuildEditor-Windows.ps1 -EngineRoot $env:UE_5_4_ROOT
```

The expected target is `KurdishLifeEditor Win64 Development`. A successful script exit is the first required build milestone. Save the full output/log if the build fails and fix the first compiler error before proceeding.

## 4. Create a first preview level in the editor

There is currently no committed `.umap` preview level. In Unreal Editor:

1. Create a new empty level and save it as `Content/Maps/KurdishLifePreview.umap`.
2. Add an actor of class `KurdishLifeCityBuilder` to the level. Its defaults generate a small procedural greybox: 5 blocks per side, 1100 cm block spacing, placeholder buildings, ground, sidewalks and streetlights.
3. Select the builder and adjust its **City**, **City|Buildings**, and **City|Visuals** properties in Details. Keep the initial grid small while validating layout and editor responsiveness.
4. Add a Player Start above a clear road area. The configured GameMode uses `AKurdishLifeCharacter` as its default pawn.
5. Build lighting and save the level. Reopen it once to confirm the generated actor content reconstructs as expected.

The builder creates generic placeholder blocks, not a surveyed or art-directed reconstruction of Sulaymaniyah. Add local roads, landmarks, signs, materials and licensed assets only after the basic level is stable.

## 5. Editor test checklist

- [ ] Project opens in Unreal Engine 5.4 without module/load errors.
- [ ] Development Editor target builds successfully.
- [ ] `KurdishLifePreview.umap` saves and reopens.
- [ ] GameMode spawns the third-person character at Player Start.
- [ ] WASD movement, mouse look and Shift sprint work.
- [ ] Gamepad left-stick movement, right-stick look and sprint button work.
- [ ] City builder generates ground, roads, sidewalks, buildings and lights without errors.
- [ ] Vehicle pawn can be placed and its throttle, steering, brake and camera inputs are checked in PIE.
- [ ] Vehicle enter/exit or possession flow is implemented and tested before presenting driving as a complete gameplay loop.
- [ ] Job/mission start, completion, reward saturation and insufficient-funds spending are tested.
- [ ] Record a short PIE capture and keep the engine version and build result with it.

## Current honest status

The repository contains C++ source, configuration and a procedural city-builder actor. The Windows GitHub workflow runs a **source preflight only**; it does not install Unreal Engine or compile the project. The repository has not yet demonstrated a successful UE 5.4 C++ build, a saved preview map, an in-editor play session, a packaged Windows build, or an iPhone build. Character art/rig/animation, authored city assets, reliable vehicle entry/exit, NPCs/traffic, UI/save persistence and mobile touch controls remain unfinished.

Do not describe this starter as a playable GTA-scale game until those milestones are actually built and tested.
