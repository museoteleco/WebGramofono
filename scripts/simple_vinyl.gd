extends SimplePickable
class_name SimpleVinyl

signal inspection_started(vinyl: SimpleVinyl)
signal inspection_ended(vinyl: SimpleVinyl)
signal side_selected(vinyl: SimpleVinyl, song: Song)

@export var song_a: Song  # Side A song
@export var song_b: Song  # Side B song
@export var snap_pivot: Node3D

var is_inspecting: bool = false
var current_side: int = 0  # 0 = A, 1 = B

var _home_transform: Transform3D
var _inspection_start_transform: Transform3D
var _stashed_snap_zone: SimpleSnapZone = null


func _ready():
	super._ready()
	_home_transform = global_transform
	_inspection_start_transform = global_transform
	freeze = true

func can_grab() -> bool:
	return enabled and not is_inspecting and not is_held

func on_grab():
	super.on_grab()

func start_inspection():
	if is_inspecting:
		return
	
	is_inspecting = true
	_inspection_start_transform = global_transform
	set_outline_visible(false)
	
	inspection_started.emit(self)

func end_inspection():
	is_inspecting = false
	inspection_ended.emit(self)

func flip():
	current_side = 1 - current_side  # Toggle between 0 and 1
	
	# Rotate the snap_pivot (or self) 180 degrees to show other side
	var target = snap_pivot if snap_pivot else self
	var tween = create_tween()
	var target_rotation = target.rotation
	target_rotation.z += PI
	tween.tween_property(target, "rotation", target_rotation, 0.3).set_ease(Tween.EASE_OUT)

func select_current_side():
	var selected_song = song_a if current_side == 0 else song_b
	# MUST call end_inspection BEFORE emitting signal!!!
	end_inspection()
	side_selected.emit(self, selected_song)

func move_to_inspect_position(camera: Camera3D):
	if not camera:
		return
	
	var camera_forward = -camera.global_transform.basis.z
	var inspect_pos = camera.global_position + camera_forward * 0.5 + Vector3(0, -0.1, 0)
	
	var target_transform = Transform3D()
	target_transform.origin = inspect_pos
	target_transform.basis = Basis.looking_at(-camera_forward, Vector3.UP)
	target_transform.basis = target_transform.basis.rotated(Vector3.RIGHT, -PI/2)
	
	var tween = create_tween()
	tween.tween_property(self, "global_transform", target_transform, 0.3).set_ease(Tween.EASE_OUT)

func move_to_position(target_pos: Vector3, target_basis: Basis = Basis.IDENTITY):
	var target_transform = Transform3D(target_basis, target_pos)
	var tween = create_tween()
	tween.tween_property(self, "global_transform", target_transform, 0.3).set_ease(Tween.EASE_OUT)

func get_current_song() -> Song:
	return song_a if current_side == 0 else song_b

func get_other_song() -> Song:
	return song_b if current_side == 0 else song_a

func get_current_side_name() -> String:
	return "A" if current_side == 0 else "B"

func get_song_info() -> String:
	var song = get_current_song()
	if song:
		return "Side %s: %s - %s" % [get_current_side_name(), song.artist, song.title]
	return "Side %s: Unknown" % get_current_side_name()

func get_other_side_info() -> String:
	var song = get_other_song()
	var other_side = "B" if current_side == 0 else "A"
	if song:
		return "Side %s: %s - %s" % [other_side, song.artist, song.title]
	return "Side %s: Unknown" % other_side

func set_stashed_snap_zone(zone: SimpleSnapZone):
	_stashed_snap_zone = zone

func get_stashed_snap_zone() -> SimpleSnapZone:
	return _stashed_snap_zone

func return_to_stash():
	if _stashed_snap_zone:
		move_to_position(_stashed_snap_zone.global_position, Basis.IDENTITY)
	else:
		var tween = create_tween()
		tween.tween_property(self, "global_transform", _home_transform, 0.3).set_ease(Tween.EASE_OUT)
	
	if enabled:
		var tween2 = create_tween()
		tween2.tween_interval(0.3)
		tween2.tween_callback(func(): set_outline_visible(true))
