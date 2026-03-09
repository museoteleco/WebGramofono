extends CanvasLayer

signal finished

@export var logos_duration: float = 3.0
@export var title_duration: float = 3.0
@export var fade_duration: float = 1.0

@onready var content: Control = $Content
@onready var logos_container: VBoxContainer = $Content/LogosContainer
@onready var title_container: VBoxContainer = $Content/TitleContainer
@onready var instructions_container: VBoxContainer = $Content/InstructionsContainer
@onready var click_message: Label = $Content/InstructionsContainer/ClickMessage

var _can_click: bool = false


func _ready():
	_start_sequence()

func _start_sequence():
	title_container.visible = false
	instructions_container.visible = false
	
	await get_tree().create_timer(logos_duration).timeout
	
	var tween = create_tween()
	tween.tween_property(logos_container, "modulate", Color(1, 1, 1, 0), 0.5)
	await tween.finished
	
	logos_container.visible = false
	
	title_container.visible = true
	title_container.modulate = Color(1, 1, 1, 0)
	
	var fade_in_title = create_tween()
	fade_in_title.tween_property(title_container, "modulate", Color(1, 1, 1, 1), 0.5)
	await fade_in_title.finished
	
	await get_tree().create_timer(title_duration).timeout
	
	var fade_out_title = create_tween()
	fade_out_title.tween_property(title_container, "modulate", Color(1, 1, 1, 0), 0.5)
	await fade_out_title.finished
	
	title_container.visible = false
	
	instructions_container.visible = true
	instructions_container.modulate = Color(1, 1, 1, 0)
	
	var fade_in_instructions = create_tween()
	fade_in_instructions.tween_property(instructions_container, "modulate", Color(1, 1, 1, 1), 0.5)
	await fade_in_instructions.finished
	
	_can_click = true

func _input(event):
	if _can_click and event is InputEventMouseButton and event.pressed:
		_can_click = false
		_fade_out_and_finish()

func _fade_out_and_finish():
	finished.emit()
	
	var tween = create_tween()
	tween.tween_property(content, "modulate", Color(1, 1, 1, 0), fade_duration)
	await tween.finished
	
	visible = false
