extends Node3D

const BLOCK_LABELS := ["Grass", "Soil", "Stone", "Sand", "Wood"]

var player: CharacterBody3D
var world: Node3D
var day_time := 0.22
var debug_visible := false
var paused := false
var autosave_timer := 0.0

@onready var hud: CanvasLayer = $HUD
@onready var block_name: Label = $HUD/TopLeft/BlockName
@onready var status_label: Label = $HUD/TopLeft/Status
@onready var debug_label: Label = $HUD/Debug
@onready var pause_panel: PanelContainer = $HUD/PausePanel


func _ready() -> void:
	_create_environment()
	world = Node3D.new()
	world.set_script(load("res://Scripts/voxel_world.gd"))
	world.name = "VoxelWorld"
	add_child(world)

	player = CharacterBody3D.new()
	player.set_script(load("res://Scripts/player_controller.gd"))
	player.name = "Player"
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.36
	capsule.height = 1.8
	collider.shape = capsule
	collider.position.y = 0.9
	player.add_child(collider)
	add_child(player)
	var spawn_x := 8
	var spawn_z := 8
	player.position = Vector3(spawn_x + 0.5, world.terrain_height(spawn_x, spawn_z) + 2.0, spawn_z + 0.5)
	if GameState.saved_player_position.size() == 3:
		player.position = Vector3(
			float(GameState.saved_player_position[0]),
			float(GameState.saved_player_position[1]),
			float(GameState.saved_player_position[2])
		)
	player.block_action.connect(_on_block_action)
	world.initialize(player)
	GameState.save_world(player.global_position)

	$HUD/Hotbar/Slots.get_child(0).grab_focus()
	$HUD/PausePanel/Buttons/Resume.pressed.connect(_resume)
	$HUD/PausePanel/Buttons/SaveAndMenu.pressed.connect(_save_and_menu)
	_update_hud()


func _process(delta: float) -> void:
	if player == null:
		return
	day_time = fposmod(day_time + delta / 900.0, 1.0)
	var sun: DirectionalLight3D = $Sun
	sun.rotation.x = lerpf(-1.1, 1.1, day_time)
	var daylight := clampf(sin(day_time * TAU) * 0.75 + 0.4, 0.12, 1.0)
	sun.light_energy = daylight
	autosave_timer += delta
	if autosave_timer >= 60.0:
		autosave_timer = 0.0
		GameState.save_world(player.global_position)
	_update_hud()
	if debug_visible:
		debug_label.text = "FPS %d  |  XYZ %.1f, %.1f, %.1f  |  Seed %d" % [
			Engine.get_frames_per_second(), player.global_position.x,
			player.global_position.y, player.global_position.z, GameState.world_seed
		]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()


func _create_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.29, 0.48)
	sky_material.sky_horizon_color = Color(0.64, 0.78, 0.88)
	sky_material.ground_bottom_color = Color(0.09, 0.11, 0.12)
	sky_material.ground_horizon_color = Color(0.48, 0.55, 0.58)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.15
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.54, 0.68, 0.76)
	environment.fog_density = 0.006
	var environment_node := WorldEnvironment.new()
	environment_node.environment = environment
	add_child(environment_node)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation = Vector3(-0.4, 0.5, 0)
	sun.light_color = Color(1.0, 0.91, 0.74)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)


func _on_block_action(place: bool, cell: Vector3i) -> void:
	var existing: int = world.get_block(cell)
	if place:
		if existing == 0:
			world.set_block(cell, player.selected_block())
	else:
		if existing != 0:
			world.set_block(cell, 0)


func _update_hud() -> void:
	if player == null:
		return
	block_name.text = "BLOCKVERSE  |  %s" % BLOCK_LABELS[player.selected_slot]
	status_label.text = "%s   •   Seed %d" % [GameState.game_mode, GameState.world_seed]
	for index in $HUD/Hotbar/Slots.get_child_count():
		var button: Button = $HUD/Hotbar/Slots.get_child(index)
		button.text = "%d\n%s" % [index + 1, BLOCK_LABELS[index]]
		button.modulate = Color(1.0, 0.82, 0.43) if index == player.selected_slot else Color.WHITE


func toggle_debug() -> void:
	debug_visible = not debug_visible
	debug_label.visible = debug_visible


func toggle_pause() -> void:
	paused = not paused
	pause_panel.visible = paused
	get_tree().paused = paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED


func _resume() -> void:
	paused = false
	pause_panel.hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _save_and_menu() -> void:
	GameState.save_world(player.global_position)
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and player != null:
		GameState.save_world(player.global_position)
