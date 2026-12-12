# Build and validation

## Godot project

Open the repository folder in Godot 4.8 and run the main scene. For a headless resource parse:

```sh
godot --headless --editor --path . --quit-after 5
```

The headless gameplay/save smoke test can be run with:

```sh
godot --headless --path . res://Tests/SmokeTest.tscn
```

Windows export requires the matching Godot export templates. The committed `export_presets.cfg` creates `Build/Game/Blockverse.exe`.

## Windows launcher

The WinForms launcher targets `net8.0-windows`. Build it on Windows with:

```powershell
dotnet publish .\Launcher\BlockverseLauncher.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true
```

## Installer

Build both the game and launcher first, then compile `Installer/Blockverse.iss` with Inno Setup. The installer expects build outputs in `Build/Game` and `Build/Launcher`. Do not distribute unsigned binaries as trusted software; sign release binaries before public distribution.
