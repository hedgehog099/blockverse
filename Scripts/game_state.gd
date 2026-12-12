extends Node

const SAVE_PATH := "user://world.json"
const SETTINGS_PATH := "user://settings.json"

var world_seed: int = 0
var game_mode: String = "Survival"
var modified_blocks: Dictionary = {}
var saved_player_position: Array = []
var has_loaded_world := false
var mouse_sensitivity := 0.0025
var render_distance := 3


func start_new_world(seed_value: int, mode: String) -> void:
	world_seed = seed_value
	game_mode = mode
	modified_blocks.clear()
	saved_player_position.clear()
	has_loaded_world = false


func load_world() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Could not open save file: %s" % FileAccess.get_open_error())
		return false

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Save file is invalid JSON or has an unexpected format.")
		return false
	if not parsed.has("seed") or not parsed.has("blocks"):
		push_error("Save file is missing required world data.")
		return false

	world_seed = int(parsed["seed"])
	game_mode = str(parsed.get("mode", "Survival"))
	modified_blocks = parsed["blocks"] if parsed["blocks"] is Dictionary else {}
	saved_player_position = parsed.get("player_position", [])
	has_loaded_world = true
	return true


func save_world(player_position: Vector3) -> bool:
	var data := {
		"version": 1,
		"seed": world_seed,
		"mode": game_mode,
		"blocks": modified_blocks,
		"player_position": [player_position.x, player_position.y, player_position.z]
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not write save file: %s" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(data, "\t"))
	return true


func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file == null:
		push_error("Could not open settings: %s" % FileAccess.get_open_error())
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Settings file is invalid JSON.")
		return
	mouse_sensitivity = clampf(float(parsed.get("mouse_sensitivity", mouse_sensitivity)), 0.0005, 0.01)
	render_distance = clampi(int(parsed.get("render_distance", render_distance)), 2, 6)


func save_settings() -> bool:
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not write settings: %s" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify({
		"mouse_sensitivity": mouse_sensitivity,
		"render_distance": render_distance
	}, "\t"))
	return true
