extends GameState


var _current_vinyl: SimpleVinyl = null
var _spin_speed: float = 0.1  # rotations per second (6 RPM - slow vinyl speed)
var _is_spinning: bool = false
var _tonearm_connected: bool = false


func enter_state():
	_is_spinning = true
	
	if gramophone:
		gramophone.disable_all_interactables()
	
	_current_vinyl = gramophone.mounted_vinyl if gramophone else null
	
	if _current_vinyl:
		_current_vinyl.set_interactable(false)
	
	if gramophone and gramophone.tonearm:
		gramophone.tonearm.set_outline_color(GameColors.OUTLINE_ASSEMBLE)
		gramophone.tonearm.set_interactable(true)
		if not gramophone.tonearm.mounted.is_connected(_on_tonearm_mounted):
			gramophone.tonearm.mounted.connect(_on_tonearm_mounted)
		_tonearm_connected = true
	
	if gramophone and gramophone.brake:
		gramophone.brake.set_outline_color(GameColors.OUTLINE_DISASSEMBLE)
		gramophone.brake.set_interactable(true)
		gramophone.brake.engaged.connect(_on_brake_engaged)
	
	if gramophone:
		gramophone.set_instructions("Coloca el brazo para empezar a reproducir", "Activa el freno para detener el vinilo")

func exit_state():
	_is_spinning = false
	
	if gramophone and gramophone.tonearm and _tonearm_connected:
		if gramophone.tonearm.mounted.is_connected(_on_tonearm_mounted):
			gramophone.tonearm.mounted.disconnect(_on_tonearm_mounted)
		gramophone.tonearm.set_interactable(false)
		_tonearm_connected = false
	
	if gramophone and gramophone.brake:
		if gramophone.brake.engaged.is_connected(_on_brake_engaged):
			gramophone.brake.engaged.disconnect(_on_brake_engaged)
		gramophone.brake.set_interactable(false)
	
	_stop_vinyl_spin()

func _process(delta: float):
	if _is_spinning and _current_vinyl:
		var target_node = _current_vinyl.snap_pivot if _current_vinyl.snap_pivot else _current_vinyl
		target_node.rotate_y(_spin_speed * TAU * delta)

func _on_brake_engaged():
	_is_spinning = false
	if gramophone:
		gramophone.stop_playback()
	goto("VinylMounted")

func _stop_vinyl_spin():
	_is_spinning = false

func _on_tonearm_mounted():
	goto("TonearmMounted")
