extends GameState


func enter_state():
	if gramophone:
		gramophone.disable_all_interactables()
		gramophone.set_instructions("Presiona 'Comenzar' para empezar")
