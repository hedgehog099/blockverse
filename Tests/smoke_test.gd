extends Node


func _ready() -> void:
	GameState.start_new_world(271828, "Creative")
	var game_scene: PackedScene = load("res://Scenes/Game.tscn")
	var game := game_scene.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame

	var world: Node = game.get_node("VoxelWorld")
	if not _require(world.get_block(Vector3i(8, 0, 8)) != 0, "Generated terrain should contain a solid base block."):
		return
	if not _require(world.get_block(Vector3i(8, 39, 8)) == 0, "Space above terrain should be empty."):
		return

	var edited_cell := Vector3i(8, 20, 8)
	world.set_block(edited_cell, 5)
	if not _require(world.get_block(edited_cell) == 5, "Placed block should be queryable."):
		return
	world.set_block(edited_cell, 0)
	if not _require(world.get_block(edited_cell) == 0, "Removed block should remain removed."):
		return

	var player: CharacterBody3D = game.get_node("Player")
	if not _require(GameState.save_world(player.global_position), "World save should succeed."):
		return
	GameState.modified_blocks.clear()
	if not _require(GameState.load_world(), "Saved world should load."):
		return
	if not _require(GameState.modified_blocks.has("8,20,8"), "Block edits should be persisted."):
		return
	if not _require(GameState.modified_blocks["8,20,8"] == 0, "Removed terrain should be persisted."):
		return

	print("BLOCKVERSE smoke test passed.")
	get_tree().quit(0)


func _require(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error(message)
	get_tree().quit(1)
	return false
