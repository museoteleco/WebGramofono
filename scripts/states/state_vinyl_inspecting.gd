extends GameState


func enter_state():
	if gramophone:
		gramophone.disable_all_interactables()
	
	var vinyl = gramophone.inspecting_vinyl if gramophone else null
	if not vinyl:
		goto("FilterMounted")
		return
	
	vinyl.start_inspection()
	
	vinyl.side_selected.connect(_on_vinyl_selected)
	
	if gramophone and gramophone.ui:
		gramophone.ui.show_vinyl_inspection(vinyl)
	
	_update_instructions()


func exit_state():
	var vinyl = gramophone.inspecting_vinyl if gramophone else null
	if vinyl:
		if vinyl.side_selected.is_connected(_on_vinyl_selected):
			vinyl.side_selected.disconnect(_on_vinyl_selected)
	
	if gramophone and gramophone.ui:
		gramophone.ui.hide_vinyl_inspection()


func _update_instructions():
	if gramophone:
		gramophone.set_instructions("Usa los botones para Girar o Elegir el vinilo", "")


func _on_vinyl_selected(vinyl: SimpleVinyl, song: Song):
	if gramophone:
		gramophone.selected_song = song
		gramophone.mounted_vinyl = vinyl
	goto("VinylMounted")


func flip_vinyl():
	var vinyl = gramophone.inspecting_vinyl if gramophone else null
	if vinyl:
		vinyl.flip()
		var tween = create_tween()
		tween.tween_interval(0.35)
		tween.tween_callback(func():
			_update_instructions()
			if gramophone and gramophone.ui:
				gramophone.ui.update_vinyl_display(vinyl)
		)


func select_vinyl():
	var vinyl = gramophone.inspecting_vinyl if gramophone else null
	if vinyl:
		vinyl.select_current_side()
