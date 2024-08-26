class_name State
extends Node

var controller_ref :Controller

func _setup(args:Array = []) -> void:
	pass

func init_state() -> void:
	pass

func _state_input(event:InputEvent) -> void:
	pass

func end_state() -> void:
	pass

func change_state(state_name:String, args:Array = []):
	get_parent().change_state(state_name, args)

static func generate() -> State:
	return new()
