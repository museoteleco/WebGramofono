extends GameState


var _current_vinyl: SimpleVinyl = null


func enter_state():
	if gramophone:
		gramophone.disable_all_interactables()
	
	_current_vinyl = gramophone.inspecting_vinyl if gramophone else null
	
	if _current_vinyl:
		_current_vinyl.set_outline_color(GameColors.OUTLINE_NEUTRAL)
		_current_vinyl.set_interactable(true)
		
		if not _current_vinyl.is_held:
			_current_vinyl.picked_up.connect(_on_vinyl_picked_up_again)
	
	if gramophone and gramophone.mounted_vinyl_snap_zone:
		gramophone.mounted_vinyl_snap_zone.clear()
		gramophone.mounted_vinyl_snap_zone.set_highlight_color(GameColors.COLOR_ASSEMBLE)
		gramophone.mounted_vinyl_snap_zone.set_active(true)
		gramophone.mounted_vinyl_snap_zone.object_snapped.connect(_on_vinyl_mounted)
	
	if _current_vinyl:
		var stash_zone = _current_vinyl.get_stashed_snap_zone()
		if stash_zone:
			stash_zone.clear()
			stash_zone.set_highlight_color(GameColors.COLOR_DISASSEMBLE)
			stash_zone.set_active(true)
			stash_zone.object_snapped.connect(_on_vinyl_stashed)
	
	_update_instructions()


func _update_instructions():
	if gramophone:
		if _current_vinyl and _current_vinyl.is_held:
			gramophone.set_instructions("Coloca el vinilo en el plato", "Devuélvelo")
		else:
			gramophone.set_instructions("Coge el vinilo para moverlo", "")


func _on_vinyl_picked_up_again():
	_update_instructions()


func exit_state():
	if _current_vinyl and _current_vinyl.picked_up.is_connected(_on_vinyl_picked_up_again):
		_current_vinyl.picked_up.disconnect(_on_vinyl_picked_up_again)
	
	if gramophone and gramophone.mounted_vinyl_snap_zone:
		gramophone.mounted_vinyl_snap_zone.set_active(false)
		if gramophone.mounted_vinyl_snap_zone.object_snapped.is_connected(_on_vinyl_mounted):
			gramophone.mounted_vinyl_snap_zone.object_snapped.disconnect(_on_vinyl_mounted)
	
	if _current_vinyl:
		var stash_zone = _current_vinyl.get_stashed_snap_zone()
		if stash_zone:
			stash_zone.set_active(false)
			if stash_zone.object_snapped.is_connected(_on_vinyl_stashed):
				stash_zone.object_snapped.disconnect(_on_vinyl_stashed)
	
	_current_vinyl = null


func _on_vinyl_mounted(object: Node3D):
	if gramophone and object is SimpleVinyl:
		gramophone.inspecting_vinyl = object as SimpleVinyl
		gramophone.mounted_vinyl = object as SimpleVinyl
	goto("VinylInspecting")


func _on_vinyl_stashed(object: Node3D):
	if gramophone:
		gramophone.inspecting_vinyl = null
	goto("FilterMounted")
