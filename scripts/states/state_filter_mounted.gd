extends GameState


func enter_state():
	if gramophone:
		gramophone.disable_all_interactables()
	
	if gramophone and gramophone.filter_pickable:
		gramophone.filter_pickable.set_outline_color(GameColors.OUTLINE_DISASSEMBLE)
		gramophone.filter_pickable.set_interactable(true)
		gramophone.filter_pickable.picked_up.connect(_on_filter_picked_up)
	
	if gramophone:
		for vinyl in gramophone.vinyls:
			if vinyl:
				vinyl.set_outline_color(GameColors.OUTLINE_ASSEMBLE)
				vinyl.set_interactable(true)
				vinyl.picked_up.connect(_on_vinyl_picked_up.bind(vinyl))
	
	if gramophone:
		gramophone.set_instructions("Coge cualqier disco", "Retira el fieltro")


func exit_state():
	if gramophone and gramophone.filter_pickable:
		if gramophone.filter_pickable.picked_up.is_connected(_on_filter_picked_up):
			gramophone.filter_pickable.picked_up.disconnect(_on_filter_picked_up)
		gramophone.filter_pickable.set_interactable(false)
	
	if gramophone:
		for vinyl in gramophone.vinyls:
			if vinyl:
				if vinyl.picked_up.is_connected(_on_vinyl_picked_up.bind(vinyl)):
					vinyl.picked_up.disconnect(_on_vinyl_picked_up.bind(vinyl))
				vinyl.set_interactable(false)


func _on_filter_picked_up():
	goto("FilterPickedUp")


func _on_vinyl_picked_up(vinyl: SimpleVinyl):
	if gramophone:
		gramophone.inspecting_vinyl = vinyl
	goto("VinylPickedUp")
