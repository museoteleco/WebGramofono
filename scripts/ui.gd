extends CanvasLayer
class_name SettingsUI

signal started
signal rotate_camera(degrees: float)
signal vinyl_flip
signal vinyl_select

@export var rotation_degrees: float = 15.0

@onready var objective_container: Control = $ObjectiveContainer
@onready var rotation_container: Control = $RotationContainer
@onready var vinyl_container: Control = $VinylContainer
@onready var objective_label: RichTextLabel = $ObjectiveContainer/ObjectivePanel/MarginContainer/ObjectiveLabel
@onready var vinyl_info_label: RichTextLabel = $VinylContainer/PanelContainer/MarginContainer/VBoxContainer/VinylInfoLabel


func _ready():
	$RotationContainer/HBoxContainer/RestartButton.pressed.connect(_on_restart_pressed)
	$RotationContainer/HBoxContainer/LeftButton.pressed.connect(_on_left_pressed)
	$RotationContainer/HBoxContainer/RightButton.pressed.connect(_on_right_pressed)
	$VinylContainer/PanelContainer/MarginContainer/VBoxContainer/FlipButton.pressed.connect(_on_flip_pressed)
	$VinylContainer/PanelContainer/MarginContainer/VBoxContainer/SelectButton.pressed.connect(_on_select_pressed)
	
	vinyl_container.visible = false
	rotation_container.visible = false
	objective_container.visible = false
	
	var startup_screen = get_node_or_null("../StartupScreen")
	if startup_screen:
		startup_screen.finished.connect(_on_startup_finished)

func _on_startup_finished():
	objective_container.visible = true
	rotation_container.visible = true
	started.emit()

func _on_restart_pressed() -> void:
	if is_inside_tree() and get_tree():
		get_tree().reload_current_scene()

func _on_left_pressed():
	rotate_camera.emit(rotation_degrees)

func _on_right_pressed():
	rotate_camera.emit(-rotation_degrees)

func _on_flip_pressed():
	vinyl_flip.emit()

func _on_select_pressed():
	vinyl_select.emit()

func set_instructions(assemble_text: String = "", disassemble_text: String = "") -> void:
	var text_parts = []
	if assemble_text != "":
		text_parts.append("Para montar:\n[color=#66cc88]%s[/color]" % assemble_text)
	if disassemble_text != "":
		if text_parts.size() > 0:
			text_parts.append("\n")
		text_parts.append("Para desmontar:\n[color=#d9887a]%s[/color]" % disassemble_text)
	objective_label.text = "".join(text_parts)

func show_vinyl_inspection(vinyl: SimpleVinyl) -> void:
	vinyl_container.visible = true
	rotation_container.visible = false
	_update_vinyl_info(vinyl)

func hide_vinyl_inspection() -> void:
	vinyl_container.visible = false
	rotation_container.visible = true

func _update_vinyl_info(vinyl: SimpleVinyl) -> void:
	if vinyl:
		var current = vinyl.get_current_song()
		var current_side = vinyl.get_current_side_name()
		vinyl_info_label.text = "[center]Lado %s\n%s\n[i]%s[/i][/center]" % [
			current_side,
			current.artist if current else "?",
			current.title if current else "?"
		]

func update_vinyl_display(vinyl: SimpleVinyl) -> void:
	_update_vinyl_info(vinyl)
