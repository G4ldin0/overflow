class_name StateMachine
extends Node


@export var actual_state:State
var states:Dictionary


func _ready():
	for child in get_children():
		states[child.name] = child
		if actual_state == null:
			actual_state = child
		if actual_state != child:
			remove_child(child)
	actual_state.controller_ref = get_parent()
	actual_state.init_state()


func _state_input(event:InputEvent):
	actual_state._state_input(event)
	

func change_state(state_name:String, args:Array = []):
	var check_state:State = states.get(state_name)
	if check_state != null:
		remove_child(actual_state)
		actual_state = check_state
		actual_state._setup(args)
		actual_state.controller_ref = get_parent()
		actual_state.init_state()
		add_child(actual_state)
	else:
		push_error("Estado não existente")
