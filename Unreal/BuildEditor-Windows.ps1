# Build the Unreal Editor target for Kurdish Life using the installed UE 5.4 toolchain.
[CmdletBinding()]
param(
    [string]$EngineRoot = $env:UE_5_4_ROOT,
    [switch]$PreflightOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$ProjectFile = Join-Path $PSScriptRoot "KurdishLife.uproject"
if (-not (Test-Path -LiteralPath $ProjectFile -PathType Leaf)) {
    Write-Error "Project file not found: $ProjectFile"
    exit 2
}

try {
    $ProjectDescriptor = Get-Content -LiteralPath $ProjectFile -Raw | ConvertFrom-Json -ErrorAction Stop
}
catch {
    Write-Error "Project descriptor is not valid JSON: $($_.Exception.Message)"
    exit 2
}

if ($ProjectDescriptor.EngineAssociation -ne "5.4") {
    Write-Error "KurdishLife.uproject must target Unreal Engine 5.4; found '$($ProjectDescriptor.EngineAssociation)'."
    exit 2
}

$RuntimeModules = @($ProjectDescriptor.Modules | Where-Object {
    $_.Name -eq "KurdishLife" -and $_.Type -eq "Runtime"
})
if ($RuntimeModules.Count -ne 1) {
    Write-Error "KurdishLife.uproject must declare exactly one Runtime module named KurdishLife."
    exit 2
}

$RequiredProjectFiles = @(
    "Source\KurdishLife.Target.cs",
    "Source\KurdishLifeEditor.Target.cs",
    "Source\KurdishLife\KurdishLife.Build.cs",
    "Source\KurdishLife\KurdishLife.h",
    "Source\KurdishLife\KurdishLife.cpp",
    "Source\KurdishLife\KurdishLifeCharacter.h",
    "Source\KurdishLife\KurdishLifeCharacter.cpp",
    "Source\KurdishLife\KurdishLifeCityBuilder.h",
    "Source\KurdishLife\KurdishLifeCityBuilder.cpp",
    "Source\KurdishLife\KurdishLifeGameModeBase.h",
    "Source\KurdishLife\KurdishLifeGameModeBase.cpp",
    "Source\KurdishLife\KurdishLifeProgressionComponent.h",
    "Source\KurdishLife\KurdishLifeProgressionComponent.cpp",
    "Source\KurdishLife\KurdishLifeVehiclePawn.h",
    "Source\KurdishLife\KurdishLifeVehiclePawn.cpp",
    "Config\DefaultEngine.ini",
    "Config\DefaultInput.ini"
)
foreach ($RelativePath in $RequiredProjectFiles) {
    $RequiredPath = Join-Path $PSScriptRoot $RelativePath
    if (-not (Test-Path -LiteralPath $RequiredPath -PathType Leaf)) {
        Write-Error "Required Unreal project file is missing: $RequiredPath"
        exit 2
    }
}

# Check that every legacy input name bound in C++ has a matching entry in DefaultInput.ini.
$InputConfigPath = Join-Path $PSScriptRoot "Config\DefaultInput.ini"
$InputConfig = Get-Content -LiteralPath $InputConfigPath -Raw
$BindingSourceFiles = @(
    "Source\KurdishLife\KurdishLifeCharacter.cpp",
    "Source\KurdishLife\KurdishLifeVehiclePawn.cpp"
)
foreach ($RelativePath in $BindingSourceFiles) {
    $SourcePath = Join-Path $PSScriptRoot $RelativePath
    $SourceText = Get-Content -LiteralPath $SourcePath -Raw

    foreach ($Match in [regex]::Matches($SourceText, 'BindAxis\(\s*"([^"]+)"')) {
        $AxisName = $Match.Groups[1].Value
        $Pattern = '(?m)^[ \t]*\+?AxisMappings[ \t]*=[ \t]*\([^)\r\n]*AxisName[ \t]*=[ \t]*"' + [regex]::Escape($AxisName) + '"[^)\r\n]*\bKey[ \t]*='
        if (-not [regex]::IsMatch($InputConfig, $Pattern)) {
            Write-Error "C++ axis binding '$AxisName' in '$RelativePath' has no AxisMappings entry with a Key= binding in Config\DefaultInput.ini."
            exit 2
        }
    }

    foreach ($Match in [regex]::Matches($SourceText, 'BindAction\(\s*"([^"]+)"')) {
        $ActionName = $Match.Groups[1].Value
        $Pattern = '(?m)^[ \t]*\+?ActionMappings[ \t]*=[ \t]*\([^)\r\n]*ActionName[ \t]*=[ \t]*"' + [regex]::Escape($ActionName) + '"[^)\r\n]*\bKey[ \t]*='
        if (-not [regex]::IsMatch($InputConfig, $Pattern)) {
            Write-Error "C++ action binding '$ActionName' in '$RelativePath' has no ActionMappings entry with a Key= binding in Config\DefaultInput.ini."
            exit 2
        }
    }

    # Confirm every member function used by an input binding is declared in its matching header.
    $HeaderPath = [System.IO.Path]::ChangeExtension($SourcePath, ".h")
    if (-not (Test-Path -LiteralPath $HeaderPath -PathType Leaf)) {
        Write-Error "Header for input binding source is missing: $HeaderPath"
        exit 2
    }
    $HeaderText = Get-Content -LiteralPath $HeaderPath -Raw
    $HandlerPattern = 'Bind(?:Axis|Action)\(\s*"[^"]+"\s*,\s*this\s*,\s*&([A-Za-z_][A-Za-z0-9_]*)::([A-Za-z_][A-Za-z0-9_]*)\s*\)'
    foreach ($Match in [regex]::Matches($SourceText, $HandlerPattern)) {
        $ClassName = $Match.Groups[1].Value
        $HandlerName = $Match.Groups[2].Value
        $DeclarationPattern = '\b' + [regex]::Escape($HandlerName) + '\s*[(]'
        if (-not [regex]::IsMatch($HeaderText, $DeclarationPattern)) {
            Write-Error "Bound input handler '$HandlerName' in '$RelativePath' is not declared in '$HeaderPath'."
            exit 2
        }

        # Catch a missing out-of-line implementation before the Unreal linker reports it.
        $DefinitionPattern = '\b' + [regex]::Escape($ClassName) + '::' + [regex]::Escape($HandlerName) + '\s*[(]'
        if (-not [regex]::IsMatch($SourceText, $DefinitionPattern)) {
            Write-Error "Bound input handler '$ClassName::$HandlerName' in '$RelativePath' has no matching C++ definition."
            exit 2
        }
    }}

# Confirm the project default GameMode is wired to the C++ third-person character.
$EngineConfigPath = Join-Path $PSScriptRoot "Config\DefaultEngine.ini"
$EngineConfig = Get-Content -LiteralPath $EngineConfigPath -Raw
$ExpectedGameMode = "/Script/KurdishLife.KurdishLifeGameModeBase"
$GameModePattern = '(?m)^[ \t]*GlobalDefaultGameMode[ \t]*=[ \t]*' + [regex]::Escape($ExpectedGameMode) + '[ \t]*\r?$'
if (-not [regex]::IsMatch($EngineConfig, $GameModePattern)) {
    Write-Error "Config\DefaultEngine.ini must set GlobalDefaultGameMode to '$ExpectedGameMode'."
    exit 2
}

$GameModeSourcePath = Join-Path $PSScriptRoot "Source\KurdishLife\KurdishLifeGameModeBase.cpp"
$GameModeSource = Get-Content -LiteralPath $GameModeSourcePath -Raw
$DefaultPawnPattern = 'DefaultPawnClass\s*=\s*AKurdishLifeCharacter::StaticClass\(\)\s*;'
if (-not [regex]::IsMatch($GameModeSource, $DefaultPawnPattern)) {
    Write-Error "KurdishLifeGameModeBase must assign AKurdishLifeCharacter as its DefaultPawnClass."
    exit 2
}

# Guard third-person sprint state so it cannot leak across possession hand-offs.
$CharacterSourcePath = Join-Path $PSScriptRoot "Source\KurdishLife\KurdishLifeCharacter.cpp"
$CharacterSource = Get-Content -LiteralPath $CharacterSourcePath -Raw
if (-not [regex]::IsMatch($CharacterSource, 'void\s+AKurdishLifeCharacter::UnPossessed\s*\(\s*\)\s*\{[\s\S]*?Super::UnPossessed\s*\(\s*\)\s*;[\s\S]*?GetCharacterMovement\(\)->MaxWalkSpeed\s*=\s*WalkSpeed\s*;')) {
    Write-Error "KurdishLifeCharacter::UnPossessed must call Super::UnPossessed() and restore WalkSpeed."
    exit 2
}

# Check the source-level collision contract used by the vehicle/city greybox sweep.
$VehicleSourcePath = Join-Path $PSScriptRoot "Source\KurdishLife\KurdishLifeVehiclePawn.cpp"
$VehicleSource = Get-Content -LiteralPath $VehicleSourcePath -Raw

# Guard the vehicle hand-off cleanup so stale input cannot survive un-possession.
if (-not [regex]::IsMatch($VehicleSource, 'void\s+AKurdishLifeVehiclePawn::UnPossessed\s*\(\s*\)\s*\{[\s\S]*?Super::UnPossessed\s*\(\s*\)\s*;')) {
    Write-Error "KurdishLifeVehiclePawn must call Super::UnPossessed() in its UnPossessed override."
    exit 2
}
foreach ($ResetPattern in @(
    'ThrottleInput\s*=\s*0\.0f\s*;',
    'Steering\s*=\s*0\.0f\s*;',
    'bBraking\s*=\s*false\s*;',
    'Speed\s*=\s*0\.0f\s*;',
    'bBlockedUntilThrottleRelease\s*=\s*false\s*;'
)) {
    if (-not [regex]::IsMatch($VehicleSource, 'void\s+AKurdishLifeVehiclePawn::UnPossessed\s*\(\s*\)\s*\{[\s\S]*?' + $ResetPattern + '[\s\S]*?\}')) {
        Write-Error "KurdishLifeVehiclePawn::UnPossessed must reset all movement and collision-latch state."
        exit 2
    }
}

if (-not [regex]::IsMatch($VehicleSource, 'CarBody->SetCollisionProfileName\(TEXT\("BlockAll"\)\)\s*;')) {
    Write-Error "KurdishLifeVehiclePawn must assign the BlockAll collision profile to CarBody."
    exit 2
}
if (-not [regex]::IsMatch($VehicleSource, 'CarBody->SetCollisionEnabled\(ECollisionEnabled::QueryOnly\)\s*;')) {
    Write-Error "KurdishLifeVehiclePawn must keep CarBody query collision enabled for swept movement."
    exit 2
}

$CitySourcePath = Join-Path $PSScriptRoot "Source\KurdishLife\KurdishLifeCityBuilder.cpp"
$CitySource = Get-Content -LiteralPath $CitySourcePath -Raw
if (-not [regex]::IsMatch($CitySource, 'Buildings->SetCollisionProfileName\(TEXT\("BlockAll"\)\)\s*;')) {
    Write-Error "KurdishLifeCityBuilder must assign the BlockAll collision profile to generated buildings."
    exit 2
}
if (-not [regex]::IsMatch($CitySource, 'Buildings->SetCollisionEnabled\(ECollisionEnabled::QueryAndPhysics\)\s*;')) {
    Write-Error "KurdishLifeCityBuilder must enable query/physics collision on generated buildings."
    exit 2
}

# Confirm both vehicle transforms use swept movement and either blocking hit is handled.
if (-not [regex]::IsMatch($VehicleSource, 'AddActorLocalRotation\(SteeringDelta,\s*true,\s*&RotationHit\)')) {
    Write-Error "KurdishLifeVehiclePawn must sweep steering rotation and capture RotationHit."
    exit 2
}
if (-not [regex]::IsMatch($VehicleSource, 'AddActorLocalOffset\(FVector\(Speed\s*\*\s*DeltaSeconds,\s*0\.0f,\s*0\.0f\),\s*true,\s*&MovementHit\)')) {
    Write-Error "KurdishLifeVehiclePawn must sweep translation and capture MovementHit."
    exit 2
}
if (-not [regex]::IsMatch($VehicleSource, 'RotationHit\.IsValidBlockingHit\(\)\s*\|\|\s*MovementHit\.IsValidBlockingHit\(\)')) {
    Write-Error "KurdishLifeVehiclePawn must handle blocking hits from both rotation and translation sweeps."
    exit 2
}

Write-Host "Project descriptor, required files, input declarations, bound handler declarations and third-person GameMode and vehicle/city collision wiring passed preflight checks."

if ($PreflightOnly) {
    Write-Host "Preflight-only mode: Unreal installation and C++ compilation were not checked."
    exit 0
}

if ([string]::IsNullOrWhiteSpace($EngineRoot)) {
    $EngineRoot = "C:\Program Files\Epic Games\UE_5.4"
}

$BuildScript = Join-Path $EngineRoot "Engine\Build\BatchFiles\Build.bat"
$BuildVersionFile = Join-Path $EngineRoot "Engine\Build\Build.version"

if (-not (Test-Path -LiteralPath $BuildScript -PathType Leaf)) {
    Write-Error "Unreal Build.bat not found under '$EngineRoot'. Pass -EngineRoot or set UE_5_4_ROOT."
    exit 2
}

if (-not (Test-Path -LiteralPath $BuildVersionFile -PathType Leaf)) {
    Write-Error "Unreal Build.version not found under '$EngineRoot'. Check the EngineRoot path."
    exit 2
}

$EngineVersion = Get-Content -LiteralPath $BuildVersionFile -Raw | ConvertFrom-Json
if ($EngineVersion.MajorVersion -ne 5 -or $EngineVersion.MinorVersion -ne 4) {
    Write-Error "This project targets Unreal Engine 5.4, but the selected engine reports $($EngineVersion.MajorVersion).$($EngineVersion.MinorVersion)."
    exit 2
}

Write-Host "Building KurdishLifeEditor (Win64 Development) with Unreal Engine 5.4..."
$BuildArguments = @(
    "KurdishLifeEditor",
    "Win64",
    "Development",
    "-Project=$ProjectFile",
    "-WaitMutex",
    "-NoHotReloadFromIDE"
)

& $BuildScript @BuildArguments
$BuildExitCode = $LASTEXITCODE

if ($BuildExitCode -ne 0) {
    Write-Error "UnrealBuildTool failed with exit code $BuildExitCode."
    exit $BuildExitCode
}

Write-Host "Editor target build completed. Open KurdishLife.uproject in Unreal Editor to create and test the preview map."
exit 0
