extends GameState


var _current_vinyl: SimpleVinyl = null
var _spin_speed: float = 0.1  # same as VinylSpinning
var _is_spinning: bool = false


func enter_state():
	_is_spinning = true
	
	if gramophone:
		gramophone.disable_all_interactables()
	
	_current_vinyl = gramophone.mounted_vinyl if gramophone else null
	
	if gramophone and gramophone.tonearm:
		gramophone.tonearm.set_outline_color(GameColors.OUTLINE_DISASSEMBLE)
		gramophone.tonearm.set_interactable(true)
		if not gramophone.tonearm.stowed.is_connected(_on_tonearm_stowed):
			gramophone.tonearm.stowed.connect(_on_tonearm_stowed)
	
	if gramophone:
		gramophone.start_playback()
		gramophone.set_instructions("Disfruta de la música", "Devuelve el brazo para detener la música")


func exit_state():
	_is_spinning = false
	
	if gramophone and gramophone.tonearm:
		if gramophone.tonearm.stowed.is_connected(_on_tonearm_stowed):
			gramophone.tonearm.stowed.disconnect(_on_tonearm_stowed)
		gramophone.tonearm.set_interactable(false)
	
	if gramophone:
		gramophone.stop_playback()


func _process(delta: float):
	if _is_spinning and _current_vinyl:
		var target_node = _current_vinyl.snap_pivot if _current_vinyl.snap_pivot else _current_vinyl
		target_node.rotate_y(_spin_speed * TAU * delta)


func _on_tonearm_stowed():
	if gramophone and gramophone.tonearm:
		gramophone.tonearm.set_outline_color(GameColors.OUTLINE_ASSEMBLE)
	
	if gramophone:
		gramophone.stop_playback()
	
	goto("BrakeDisengaged")
