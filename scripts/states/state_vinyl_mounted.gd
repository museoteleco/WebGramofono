extends GameState


var _current_vinyl: SimpleVinyl = null
var _vinyl_spinning: bool = false


func enter_state():
	if gramophone:
		gramophone.disable_all_interactables()
	
	_current_vinyl = gramophone.mounted_vinyl if gramophone else null
	if _current_vinyl:
		_current_vinyl.set_outline_color(GameColors.OUTLINE_DISASSEMBLE)
		_current_vinyl.set_interactable(true)
		_current_vinyl.picked_up.connect(_on_vinyl_picked_up)
	
	if gramophone and gramophone.brake:
		gramophone.brake.set_outline_color(GameColors.OUTLINE_ASSEMBLE)
		gramophone.brake.set_interactable(true)
		gramophone.brake.disengaged.connect(_on_brake_disengaged)
	
	if gramophone:
		var song = gramophone.selected_song
		var assemble_text = "Desactiva el freno para hacer girar el vinilo"
		var disassemble_text = "Coge el vinilo para cambiarlo"
		gramophone.set_instructions(assemble_text, disassemble_text)


func exit_state():
	if _current_vinyl:
		if _current_vinyl.picked_up.is_connected(_on_vinyl_picked_up):
			_current_vinyl.picked_up.disconnect(_on_vinyl_picked_up)
		_current_vinyl.set_interactable(false)
		_current_vinyl = null
	
	if gramophone and gramophone.brake:
		if gramophone.brake.disengaged.is_connected(_on_brake_disengaged):
			gramophone.brake.disengaged.disconnect(_on_brake_disengaged)
		gramophone.brake.set_interactable(false)


func _on_brake_disengaged():
	_start_vinyl_spin()
	goto("BrakeDisengaged")


func _on_vinyl_picked_up():
	if gramophone:
		gramophone.inspecting_vinyl = _current_vinyl
		gramophone.mounted_vinyl = null
		gramophone.selected_song = null
	goto("VinylPickedUp")


func _start_vinyl_spin():
	if _current_vinyl:
		_vinyl_spinning = true
