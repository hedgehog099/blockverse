param(
    [string]$Godot = "godot",
    [string]$Configuration = "Release"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$gameOutput = Join-Path $root "Build/Game"
$launcherOutput = Join-Path $root "Build/Launcher"

if (-not (Get-Command $Godot -ErrorAction SilentlyContinue)) {
    throw "Godot 4.x was not found. Install Godot and pass -Godot with its executable path."
}

New-Item -ItemType Directory -Force -Path $gameOutput | Out-Null
New-Item -ItemType Directory -Force -Path $launcherOutput | Out-Null

& $Godot --headless --path $root --export-release "Windows Desktop" (Join-Path $gameOutput "Blockverse.exe")
if ($LASTEXITCODE -ne 0) {
    throw "Godot export failed. Install the matching Godot export templates and check export_presets.cfg."
}

dotnet publish (Join-Path $root "Launcher/BlockverseLauncher.csproj") `
    --configuration $Configuration --runtime win-x64 --self-contained true `
    -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true `
    -p:EnableWindowsTargeting=true -o $launcherOutput
if ($LASTEXITCODE -ne 0) {
    throw "Windows launcher publish failed."
}

Write-Host "Game and launcher outputs are in Build/. Run Installer/Blockverse.iss with Inno Setup to create Setup.exe."
