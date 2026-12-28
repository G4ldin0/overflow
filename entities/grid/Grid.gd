extends Node2D
class_name Grid

signal grid_full()
signal grid_finalized()
signal block_out(id:int)

@export var size:Vector2i = Vector2i(3, 3)
var tiles:Array

@onready var layer: Array[TileMapLayer] = [$base, $locks]
@export var tile_set:TileSet

func _ready():
	if tile_set:
		layer[0].tile_set = tile_set
		layer[1].tile_set = tile_set
	
	for i in range(0, size.y):
		tiles.append([])
		for j in range(0, size.x):
			tiles[i].append(-1)
			layer[0].set_cell(Vector2i(i, j), 1, Vector2i(0, 1))

func add_color(pos:Vector2i, id:int, lock:bool) -> bool:
	if(pos.x >= size.x or pos.x < 0 or pos.y >= size.y or pos.y < 0):
		return false
	
	if(tiles[pos.y][pos.x] > 0):
		return false
	
	var target_layer:int = 1 if lock else 0
	print("atlas %s" % Vector2i(id, target_layer))
	layer[target_layer].set_cell(pos, 1, Vector2i(id, target_layer))
	if !target_layer: 
		tiles[pos.y][pos.x] = id
	_checkGrid()
	return true


# TODO: abstrair isto para classe extendida. funcionalidades de jogo dependem desta função
func _checkGrid() -> void:
	var colorsOnGrid : Array[int]
	var colorCount:int = 0
	for i in range(0, size.y):
		for j in range(0, size.x):
			var target:int = tiles[j][i]
			if(target != -1):
				colorCount += 1
				if(!colorsOnGrid.has(target) and target != 0): colorsOnGrid.append(target)
	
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
			if(tiles[index][0] != 0): 
				block_out.emit(tiles[index][0])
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
			layer[0].set_cell(Vector2i(i, index), 1, Vector2i(hold_line[i], 0))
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
			layer[0].set_cell(Vector2i(index, i), 1, Vector2i(hold_line[i], 0))
			
	_checkGrid()


func local_to_map(pos:Vector2) -> Vector2:
	return layer[0].local_to_map(pos)

func get_cell_tile_data(target_layer:int, pos:Vector2i) -> TileData:
	print('recebendo requisição para ler a posição %s na layer %s' % [pos, target_layer])
	return layer[target_layer].get_cell_tile_data(pos) #feio retornar o objeto inteiro ne mas...

func remove_color(pos:Vector2, lock:bool) -> void:
	if lock:
		print('apagando célula' +str(pos))
		layer[1].erase_cell(pos)
	else:
		layer[0].set_cell(pos, 1, Vector2i.ZERO)
		tiles[pos.y][pos.x] = 0
		_checkGrid()
