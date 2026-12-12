extends Control

@onready var seed_input: LineEdit = $Center/Panel/Margin/Content/SeedInput
@onready var mode_picker: OptionButton = $Center/Panel/Margin/Content/ModePicker
@onready var continue_button: Button = $Center/Panel/Margin/Content/ContinueButton


func _ready() -> void:
	GameState.load_settings()
	continue_button.disabled = not FileAccess.file_exists(GameState.SAVE_PATH)
	seed_input.text = str(randi())
	mode_picker.add_item("Survival")
	mode_picker.add_item("Creative")
	mode_picker.add_item("Spectator")
	$Center/Panel/Margin/Content/NewWorldButton.pressed.connect(_start_new_world)
	continue_button.pressed.connect(_continue_world)
	$Center/Panel/Margin/Content/SettingsButton.pressed.connect(_toggle_settings)
	$Center/Panel/Margin/Content/QuitButton.pressed.connect(get_tree().quit)
	$SettingsPanel/Content/CloseButton.pressed.connect(func(): $SettingsPanel.hide())
	$SettingsPanel/Content/Sensitivity.value = GameState.mouse_sensitivity * 1000.0
	$SettingsPanel/Content/Distance.value = GameState.render_distance
	$SettingsPanel/Content/Sensitivity.value_changed.connect(_save_settings)
	$SettingsPanel/Content/Distance.value_changed.connect(_save_settings)


func _start_new_world() -> void:
	var entered_seed := seed_input.text.strip_edges()
	var parsed_seed := int(entered_seed) if entered_seed.is_valid_int() else randi()
	GameState.start_new_world(parsed_seed, mode_picker.get_item_text(mode_picker.selected))
	get_tree().change_scene_to_file("res://Scenes/Game.tscn")


func _continue_world() -> void:
	if GameState.load_world():
		get_tree().change_scene_to_file("res://Scenes/Game.tscn")
	else:
		continue_button.disabled = true


func _toggle_settings() -> void:
	$SettingsPanel.visible = not $SettingsPanel.visible


func _save_settings(_value: float) -> void:
	GameState.mouse_sensitivity = $SettingsPanel/Content/Sensitivity.value / 1000.0
	GameState.render_distance = int($SettingsPanel/Content/Distance.value)
	GameState.save_settings()
