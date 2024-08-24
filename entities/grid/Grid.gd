extends TileMap

signal grid_full()
signal grid_finalized()

@export var size:Vector2i = Vector2i(3, 3)
var tiles:Array

func _ready():
	for i in range(0, size.y):
		tiles.append([])
		for j in range(0, size.x):
			tiles[i].append(-1)


func add_color(pos:Vector2i, id:int) -> bool:
	if(pos.x >= size.x or pos.y >= size.y):
		return false
	
	if(tiles[pos.y][pos.x] != -1):
		return false
	
	set_cell(0, pos, 1, Vector2i(id, 0))
	tiles[pos.y][pos.x] = id
	
	_checkGrid()
	
	#print(tiles[pos.y][pos.x])
	return true

func _checkGrid() -> void:
	var colorsOnGrid : Array[int]
	var colorCount:int
	for i in range(0, size.y):
		for j in range(0, size.x):
			var target:int = tiles[j][i]
			if(target != -1):
				colorCount += 1
				if(!colorsOnGrid.has(target)): colorsOnGrid.append(target)
	
	if(colorCount == size.x * size.y):
		if(colorsOnGrid.size() == 1):
			grid_finalized.emit()
			return
		grid_full.emit()
		return
		
