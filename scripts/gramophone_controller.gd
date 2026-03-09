extends Node3D
class_name GramophoneController

@export var state_machine: StateMachine
@export var ui: SettingsUI
@export var camera: Camera3D

@export var lid: SimpleHinge
@export var brake: SimpleBrake
@export var tonearm: SimpleTonearm
@export var audio_player: AudioStreamPlayer3D

@export var crank_pickable: SimplePickable
@export var mounted_crank_snap_zone: SimpleSnapZone
@export var stashed_crank_snap_zone: SimpleSnapZone

@export var filter_pickable: SimplePickable
@export var mounted_filter_snap_zone: SimpleSnapZone
@export var stashed_filter_snap_zone: SimpleSnapZone

@export var mounted_vinyl_snap_zone: SimpleSnapZone
var vinyls: Array[SimpleVinyl] = []  # Found automatically by group
var vinyl_stash_zones: Array[SimpleSnapZone] = []

var inspecting_vinyl: SimpleVinyl = null
var mounted_vinyl: SimpleVinyl = null
var selected_song: Song = null

var _camera_rotation_target: float = 0.0
var _camera_rotation_speed: float = 5.0


func _ready():
	if not state_machine:
		state_machine = $StateMachine as StateMachine
	
	# Pass references to all states
	if state_machine:
		for child in state_machine.get_children():
			if child is GameState:
				child.gramophone = self
	
	if ui:
		if ui.has_signal("started"):
			ui.started.connect(_on_ui_started)
		if ui.has_signal("rotate_camera"):
			ui.rotate_camera.connect(_on_rotate_camera)
		if ui.has_signal("vinyl_flip"):
			ui.vinyl_flip.connect(_on_vinyl_flip)
		if ui.has_signal("vinyl_select"):
			ui.vinyl_select.connect(_on_vinyl_select)
	
	_setup_crank()
	_find_vinyls()

func _process(delta: float):
	if camera:
		var current_y = camera.rotation_degrees.y
		if abs(current_y - _camera_rotation_target) > 0.1:
			camera.rotation_degrees.y = lerp(current_y, _camera_rotation_target, delta * _camera_rotation_speed)

func _on_ui_started():
	if state_machine:
		state_machine.change_state("LidClosed")

# Rotation clamped to reasonable range (-45 to 45 degrees)
func _on_rotate_camera(degrees: float):
	_camera_rotation_target += degrees
	_camera_rotation_target = clamp(_camera_rotation_target, -45.0, 45.0)

func _on_vinyl_flip():
	var current_state = state_machine.get_current_state() if state_machine else null
	if current_state and current_state.has_method("flip_vinyl"):
		current_state.flip_vinyl()

func _on_vinyl_select():
	var current_state = state_machine.get_current_state() if state_machine else null
	if current_state and current_state.has_method("select_vinyl"):
		current_state.select_vinyl()

func set_instructions(assemble_text: String = "", disassemble_text: String = ""):
	if ui:
		ui.set_instructions(assemble_text, disassemble_text)

# Call this at the start of each state to ensure a clean slate
func disable_all_interactables():
	if lid:
		lid.set_interactable(false)
	
	if brake:
		brake.set_interactable(false)
	
	if tonearm:
		tonearm.set_interactable(false)
	
	if crank_pickable:
		crank_pickable.set_interactable(false)
	if mounted_crank_snap_zone:
		mounted_crank_snap_zone.set_active(false)
	if stashed_crank_snap_zone:
		stashed_crank_snap_zone.set_active(false)
	
	if filter_pickable:
		filter_pickable.set_interactable(false)
	if mounted_filter_snap_zone:
		mounted_filter_snap_zone.set_active(false)
	if stashed_filter_snap_zone:
		stashed_filter_snap_zone.set_active(false)
	
	for vinyl in vinyls:
		if vinyl:
			vinyl.set_interactable(false)
	
	if mounted_vinyl_snap_zone:
		mounted_vinyl_snap_zone.set_active(false)
	for zone in vinyl_stash_zones:
		if zone:
			zone.set_active(false)

func _setup_crank():
	if crank_pickable and stashed_crank_snap_zone:
		crank_pickable.global_position = stashed_crank_snap_zone.global_position
		crank_pickable.set_interactable(false)

# Find all nodes in the "Vinyls" group that are children of this node
func _find_vinyls():
	vinyls.clear()
	vinyl_stash_zones.clear()
	
	for child in get_children():
		if child is SimpleVinyl and child.is_in_group("Vinyls"):
			child.set_interactable(false)
			vinyls.append(child)
			
			# Find the corresponding stash snap zone (named StashedVinylSnapZone_XXX)
			var vinyl_suffix = child.name.replace("Vinyl", "")
			var stash_zone_name = "StashedVinylSnapZone_" + vinyl_suffix
			var stash_zone = get_node_or_null(stash_zone_name) as SimpleSnapZone
			
			if stash_zone:
				vinyl_stash_zones.append(stash_zone)
				child.set_stashed_snap_zone(stash_zone)
				stash_zone.set_active(false)
				stash_zone.snap_object(child)

func start_playback():
	if not audio_player or not selected_song:
		return
	if selected_song.audio_stream:
		audio_player.stream = selected_song.audio_stream
		audio_player.play()

func stop_playback():
	if audio_player:
		audio_player.stop()
