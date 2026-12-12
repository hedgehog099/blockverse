# Architecture

## Current vertical slice

- `Scripts/game_state.gd`: shared world settings and versioned JSON save data.
- `Scripts/voxel_world.gd`: deterministic heightmap, block lookup/editing, and chunk streaming.
- `Scripts/voxel_chunk.gd`: face-culled chunk mesh and static collision mesh.
- `Scripts/player_controller.gd`: first-person controls, spectator flight, and block raycasts.
- `Scripts/game.gd`: scene composition, lighting cycle, HUD, pause, and autosave.
- `Scenes/`: menu and gameplay scene roots.
- `Launcher/`: independent WinForms launcher source. It can select, launch, and open the directory of a local game executable.
- `Shared/Config/blocks.json`: initial data catalog, kept separate for later expansion.

Chunk content is generated from the world seed; only player edits are persisted. This keeps saves small and makes regenerated terrain deterministic for a given game version. Save schema versioning is included so later migrations can be added explicitly.

## Rendering and scale

The prototype emits one mesh and one trimesh collision shape per loaded chunk, not one scene object per block. It culls faces adjacent to solid blocks and creates chunks incrementally, one per frame. Streaming is bounded by the chosen render distance. Greedy meshing, worker-thread generation, biome distribution, and disk-backed chunk deltas are planned follow-on work, not implemented claims.

## Milestones

1. **Playable foundation (current):** chunked terrain, basic controls, edits, menu, settings, and save/load.
2. **World systems:** biome/noise layers, caves, vegetation, water, and async chunk workers.
3. **Survival loop:** inventory, item drops, tools, crafting, health, and food.
4. **Presentation:** original texture atlas, sound, weather, lighting polish, and UI refinement.
5. **Release pipeline:** automated Windows exports, launcher update/repair manifest, signed installer, and release validation.
