extends GameState


func enter_state():
	if gramophone:
		gramophone.disable_all_interactables()
	
	if gramophone and gramophone.lid:
		gramophone.lid.set_outline_color(GameColors.OUTLINE_ASSEMBLE)
		gramophone.lid.set_interactable(true)
		gramophone.lid.opened.connect(_on_lid_opened)
	
	if gramophone:
		gramophone.set_instructions("Abre la tapa")


func exit_state():
	if gramophone and gramophone.lid:
		if gramophone.lid.opened.is_connected(_on_lid_opened):
			gramophone.lid.opened.disconnect(_on_lid_opened)
		gramophone.lid.set_interactable(false)


func _on_lid_opened():
	if gramophone and gramophone.lid:
		await gramophone.lid.play_animation("Opening")
	goto("LidOpen")
