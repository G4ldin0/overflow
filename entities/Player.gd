class_name PlayerRef
extends Resource

@export var name:String
@export_enum(
	"RED:1",
	"ORANGE",
	"YELLOW",
	"GREEN",
	"TEAL",
	"BLUE",
	"PURPLE",
	"PINK") var color:int
@export var turn:bool = false
@export var lock:Vector2i = Vector2i(-1, -1)
var numBlocks:int = 0
var active:bool = true
var uiRef:Control

func disable():
	active = false
	uiRef.disable()
