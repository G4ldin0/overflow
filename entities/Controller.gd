extends Node2D

@onready var grid:TileMap = %Grid
var players:Array[int] = [Enums.Colors.TEAL, Enums.Colors.RED, Enums.Colors.YELLOW]
var playerSelected:int = 0
var turnos:int = 0


func _unhandled_input(event):
	if(event is InputEventMouseButton and event.is_pressed()):
		var pos := grid.local_to_map(grid.get_local_mouse_position())
		var ok :bool = grid.add_color(pos, players[playerSelected])
		if ok: playerSelected = (playerSelected + 1) % players.size()
		print(pos)
		#print(grid.get_cell_alternative_tile(0, pos))
		var tile := grid.get_cell_tile_data(0, pos)
		if (tile): print(tile.get_custom_data_by_layer_id(0))
