extends Node
class_name GameState

var state_machine: StateMachine = null
var gramophone: Node3D = null


func _ready():
	state_machine = get_parent() as StateMachine

# Called when entering a state
func enter_state():
	pass

# Called when exiting a state
func exit_state():
	pass

# Helper to change to another state
func goto(state_name: String):
	if state_machine:
		state_machine.change_state(state_name)
