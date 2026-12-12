# BLOCKVERSE

An original voxel sandbox game. This repository is the first playable prototype, built with Godot 4.8 and GDScript, plus source for a standalone Windows launcher.

Current prototype version: **0.1.0**.

## Download

The Windows portable build is published under the repository's [GitHub Releases](https://github.com/hedgehog099/blockverse/releases). Extract the archive and run `BLOCKVERSE Launcher.exe`; it locates the bundled game in the `Game` folder.

## What works in this prototype

- Seeded, heightmap-based terrain streamed as 16 × 16 chunks.
- Chunk mesh generation that omits hidden block faces and uses shared chunk meshes/collision.
- First-person walking, gravity, jumping, sprinting, and a spectator camera.
- Five block types, a hotbar, and raycast-based placing/breaking.
- A day/night light cycle, sky, fog, and real-time shadows.
- Survival, Creative, and Spectator mode selection.
- World seed, modified blocks, and player position saved to JSON in the user's Godot data directory; autosave every minute.
- Mouse sensitivity, render-distance settings, main menu, pause screen, and a basic Windows launcher.

This is **not yet the full game described in the original specification**. There are no finished texture packs, biomes, water simulation, creatures, crafting, audio content, online updater, repair service, or prebuilt Windows installer in this first milestone. The launcher reports missing builds instead of pretending these features are available.

## Play from the Godot editor

1. Install Godot 4.8 (standard build; no .NET version needed).
2. Import this folder using **Import** in the Godot Project Manager.
3. Press **F6** to run the current scene or **F5** for the main menu.

## Controls

- **W A S D** — move; **Shift** — sprint; **Space** — jump.
- **Mouse** — look; **left click** — break; **right click** — place.
- **1–5** — select a block; **F3** — debug overlay; **Esc** — pause.
- In Spectator mode, **Space/Ctrl** move vertically.

The first click captures the mouse. Press Esc to release it.

## Windows launcher and packaging

The source for the Windows launcher is in `Launcher/`. To produce Windows builds, install Godot 4.8 with its Windows export templates, .NET 8 SDK, and Inno Setup, then run:

```powershell
.\Tools\build-windows.ps1 -Godot "C:\Path\To\Godot_v4.8-stable_win64.exe"
```

The script builds the game and self-contained launcher under `Build/`. Open `Installer/Blockverse.iss` with Inno Setup to create the setup executable. A signed installer and update/repair service require published release artifacts and signing infrastructure; those are not included yet.

See [`Docs/ARCHITECTURE.md`](Docs/ARCHITECTURE.md) and [`Docs/BUILD.md`](Docs/BUILD.md) for implementation notes.
