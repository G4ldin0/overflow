extends TileMap

signal grid_full()
signal grid_finalized()
signal block_out(id:int)

@export var size:Vector2i = Vector2i(3, 3)
var tiles:Array

func _ready():
	for i in range(0, size.y):
		tiles.append([])
		for j in range(0, size.x):
			tiles[i].append(-1)
			set_cell(0, Vector2i(i, j), 1, Vector2i(0, 1))
		
	


func add_color(pos:Vector2i, id:int, lock:bool) -> bool:
	if(pos.x >= size.x or pos.x < 0 or pos.y >= size.y or pos.y < 0):
		return false
	
	if(tiles[pos.y][pos.x] > 0):
		return false
	
	var layer := 1 if lock else 0
	print("layer %s" %layer)
	set_cell(layer, pos, 1, Vector2i(id, layer))
	
	if !layer: tiles[pos.y][pos.x] = id
	
	_checkGrid()
	
	#print(tiles[pos.y][pos.x])
	return true


# TODO: abstrair isto para classe extendida. funcionalidades de jogo dependem desta função
func _checkGrid() -> void:
	var colorsOnGrid : Array[int]
	var colorCount:int
	for i in range(0, size.y):
		for j in range(0, size.x):
			var target:int = tiles[j][i]
			if(target != -1):
				colorCount += 1
				if(!colorsOnGrid.has(target) and target != 0): colorsOnGrid.append(target)
	
	#print(colorsOnGrid)
	if(colorCount == size.x * size.y):
		if(colorsOnGrid.size() == 1):
			grid_finalized.emit()
			return
		grid_full.emit()
		return

func translate_board(axis:int, index:int, direction:int) -> void:
	var hold_line:Array[int]
	
	if axis == Enums.Axis.HORIZONTAL:
		
		if direction == Enums.Direction.LEFT:
			if(tiles[index][0] != 0): block_out.emit(tiles[index][0])
			
			for i in range(1, size.x):
				hold_line.append(tiles[index][i])
			hold_line.append(0)
			
		elif direction == Enums.Direction.RIGHT:
			if(tiles[index][size.x - 1] != 0): block_out.emit(tiles[index][size.x - 1])
			hold_line.append(0)
			for i in range(0, size.x - 1):
				hold_line.append(tiles[index][i])
				
		for i in range(0, size.x):
			tiles[index][i] = hold_line[i]
			set_cell(0, Vector2i(i, index), 1, Vector2i(hold_line[i], 0))
	else:
		
		if direction == Enums.Direction.UP:
			if(tiles[0][index] != 0): block_out.emit(tiles[0][index])
			for i in range(1, size.y):
				hold_line.append(tiles[i][index])
			hold_line.append(0)
			
		elif direction == Enums.Direction.DOWN:
			if(tiles[size.y - 1][index] != 0): block_out.emit(tiles[size.y - 1][index])
			hold_line.append(0)
			for i in range(0, size.y - 1):
				hold_line.append(tiles[i][index])
			
		for i in range(0, size.y):
			tiles[i][index] = hold_line[i]
			set_cell(0, Vector2i(index, i), 1, Vector2i(hold_line[i], 0))
			
	_checkGrid()
