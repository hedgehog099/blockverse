extends CharacterBody3D

signal block_action(place: bool, cell: Vector3i)

const WALK_SPEED := 5.2
const SPRINT_SPEED := 8.0
const JUMP_VELOCITY := 5.4
const REACH := 6.0
const HOTBAR_BLOCKS: Array[int] = [1, 2, 3, 4, 5]

var camera: Camera3D
var ray: RayCast3D
var selected_slot := 0
var is_spectator := false
var is_creative := false


func _ready() -> void:
	is_spectator = GameState.game_mode == "Spectator"
	is_creative = GameState.game_mode == "Creative"
	camera = Camera3D.new()
	camera.position.y = 1.62
	camera.fov = 78.0
	add_child(camera)
	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -REACH)
	ray.collision_mask = 1
	ray.enabled = true
	camera.add_child(ray)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * GameState.mouse_sensitivity)
		camera.rotate_x(-event.relative.y * GameState.mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-88), deg_to_rad(88))
	elif event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif event.button_index == MOUSE_BUTTON_LEFT:
			_interact(false)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_interact(true)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_5:
			selected_slot = event.keycode - KEY_1
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_F3:
			get_tree().call_group("game_hud", "toggle_debug")
		elif event.keycode == KEY_ESCAPE:
			get_tree().call_group("game_hud", "toggle_pause")


func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (global_transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	var speed := SPRINT_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED

	if is_spectator:
		var vertical := (1.0 if Input.is_key_pressed(KEY_SPACE) else 0.0) \
			- (1.0 if Input.is_key_pressed(KEY_CTRL) else 0.0)
		global_position += (direction * speed + Vector3.UP * vertical * speed) * delta
		velocity = Vector3.ZERO
		return

	if is_creative:
		var flight := (1.0 if Input.is_key_pressed(KEY_SPACE) else 0.0) \
			- (1.0 if Input.is_key_pressed(KEY_CTRL) else 0.0)
		velocity = direction * speed + Vector3.UP * flight * speed
		move_and_slide()
		return

	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()


func _interact(place: bool) -> void:
	ray.force_raycast_update()
	if not ray.is_colliding():
		return
	var hit_position: Vector3 = ray.get_collision_point()
	var normal: Vector3 = ray.get_collision_normal()
	var offset := 0.01 if place else -0.01
	var cell := Vector3i(floori(hit_position.x + normal.x * offset),
		floori(hit_position.y + normal.y * offset),
		floori(hit_position.z + normal.z * offset))
	if place:
		var player_cell := Vector3i(floori(global_position.x),
			floori(global_position.y), floori(global_position.z))
		if cell == player_cell or cell == player_cell + Vector3i.UP:
			return
	block_action.emit(place, cell)


func selected_block() -> int:
	return HOTBAR_BLOCKS[selected_slot]
