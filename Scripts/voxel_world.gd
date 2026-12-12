extends Node3D

const CHUNK_SIZE := 16
const BLOCK_AIR := 0
const BLOCK_GRASS := 1
const BLOCK_DIRT := 2
const BLOCK_STONE := 3
const BLOCK_SAND := 4
const BLOCK_WOOD := 5

var seed_value: int
var noise := FastNoiseLite.new()
var loaded_chunks: Dictionary = {}
var queued_chunks: Array[Vector2i] = []
var modified_blocks: Dictionary
var player: CharacterBody3D


func initialize(player_node: CharacterBody3D) -> void:
	player = player_node
	seed_value = GameState.world_seed
	modified_blocks = GameState.modified_blocks
	noise.seed = seed_value
	noise.frequency = 0.018
	noise.fractal_octaves = 4
	noise.fractal_gain = 0.48
	noise.fractal_lacunarity = 2.0
	_enqueue_nearby(Vector2i.ZERO)
	_update_chunk_streaming()


func _process(_delta: float) -> void:
	if player == null:
		return
	var player_chunk := Vector2i(
		floori(player.global_position.x / CHUNK_SIZE),
		floori(player.global_position.z / CHUNK_SIZE)
	)
	_update_chunk_streaming(player_chunk)
	if not queued_chunks.is_empty():
		var coord: Vector2i = queued_chunks.pop_front()
		if not loaded_chunks.has(coord):
			_create_chunk(coord)


func _enqueue_nearby(center: Vector2i) -> void:
	var radius: int = GameState.render_distance
	for ring in radius + 1:
		for x in range(-ring, ring + 1):
			for z in range(-ring, ring + 1):
				if maxi(absi(x), absi(z)) != ring:
					continue
				var coord := center + Vector2i(x, z)
				if not loaded_chunks.has(coord) and not queued_chunks.has(coord):
					queued_chunks.append(coord)


func _update_chunk_streaming(center: Vector2i = Vector2i.ZERO) -> void:
	_enqueue_nearby(center)
	for coord in loaded_chunks.keys():
		if maxi(absi(coord.x - center.x), absi(coord.y - center.y)) > GameState.render_distance + 1:
			loaded_chunks[coord].queue_free()
			loaded_chunks.erase(coord)
	for i in range(queued_chunks.size() - 1, -1, -1):
		var coord: Vector2i = queued_chunks[i]
		if maxi(absi(coord.x - center.x), absi(coord.y - center.y)) > GameState.render_distance:
			queued_chunks.remove_at(i)


func _create_chunk(coord: Vector2i) -> void:
	var chunk := Node3D.new()
	chunk.set_script(load("res://Scripts/voxel_chunk.gd"))
	add_child(chunk)
	chunk.call("build", self, coord)
	loaded_chunks[coord] = chunk


func terrain_height(x: int, z: int) -> int:
	var value := noise.get_noise_2d(float(x), float(z))
	return clampi(7 + roundi(value * 8.0), 2, 15)


func get_block(position_in_world: Vector3i) -> int:
	if position_in_world.y < 0:
		return BLOCK_STONE
	if position_in_world.y >= 40:
		return BLOCK_AIR
	var key := _block_key(position_in_world)
	if modified_blocks.has(key):
		return int(modified_blocks[key])

	var height := terrain_height(position_in_world.x, position_in_world.z)
	if position_in_world.y > height:
		return BLOCK_AIR
	if position_in_world.y == height:
		return BLOCK_GRASS if height > 4 else BLOCK_SAND
	if position_in_world.y >= height - 3:
		return BLOCK_DIRT
	return BLOCK_STONE


func set_block(position_in_world: Vector3i, block_id: int) -> void:
	if position_in_world.y < 0 or position_in_world.y >= 40:
		return
	modified_blocks[_block_key(position_in_world)] = block_id
	var chunk_coord := Vector2i(
		floori(float(position_in_world.x) / CHUNK_SIZE),
		floori(float(position_in_world.z) / CHUNK_SIZE)
	)
	_rebuild_if_loaded(chunk_coord)
	var local_x := posmod(position_in_world.x, CHUNK_SIZE)
	var local_z := posmod(position_in_world.z, CHUNK_SIZE)
	if local_x == 0: _rebuild_if_loaded(chunk_coord + Vector2i.LEFT)
	if local_x == CHUNK_SIZE - 1: _rebuild_if_loaded(chunk_coord + Vector2i.RIGHT)
	if local_z == 0: _rebuild_if_loaded(chunk_coord + Vector2i.UP)
	if local_z == CHUNK_SIZE - 1: _rebuild_if_loaded(chunk_coord + Vector2i.DOWN)


func _rebuild_if_loaded(coord: Vector2i) -> void:
	if loaded_chunks.has(coord):
		loaded_chunks[coord].call("_rebuild_mesh")


func _block_key(position_in_world: Vector3i) -> String:
	return "%d,%d,%d" % [position_in_world.x, position_in_world.y, position_in_world.z]


func block_color(block_id: int, face_index: int) -> Color:
	match block_id:
		BLOCK_GRASS:
			return Color(0.29, 0.62, 0.30) if face_index == 0 else Color(0.38, 0.34, 0.20)
		BLOCK_DIRT:
			return Color(0.43, 0.29, 0.19)
		BLOCK_STONE:
			return Color(0.45, 0.49, 0.52)
		BLOCK_SAND:
			return Color(0.78, 0.69, 0.43)
		BLOCK_WOOD:
			return Color(0.43, 0.25, 0.12)
	return Color.MAGENTA
