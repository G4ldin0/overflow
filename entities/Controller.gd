class_name Controller
extends Node2D

@onready var win_layer = %winLayer

@onready var grid:TileMap = %Grid

@onready var stateMachine:StateMachine = %GameStates

@onready var buttons:Control = %buttons
@onready var ui:Control = %UI

var buttons_ref:Array = [[], [], [], []]
var button_locks:Array = [[], [], [], []] 
var disabledButton:Button

@export var players:Array[PlayerRef]
@export var playerSelected:int = 0
var turnos:int = 0

func init_state(players: Array[PlayerRef], gridSize: Vector2i) -> void:
	self.players = players
	grid = get_node("Grid")
	print(grid)
	grid.size = gridSize
	

func _ready():
	%Camera2D.position += Vector2(grid.size * 64)
	var zoom = (grid.size.y - 3) * 0.11
	%Camera2D.zoom -= Vector2(zoom, zoom)
	
	var btnSize = 32 + 32 * zoom
	
	# adiciona blocos pretos aleatoriamente no mapa para manter a quantidade de
	# espaços disponíveis igual para todos os jogadores
	var black_blocks = grid.size.x * grid.size.y % players.size()
	if black_blocks > 0:
		var black_blocks_locations:Array[Vector2i] = [
			Vector2i(0,0), 
			Vector2i(grid.size.x - 1, 0),
			Vector2i(0, grid.size.y - 1),
			Vector2i(grid.size.x - 1, grid.size.y - 1),
			]
		for i in range(0, black_blocks):
			var rand := randi() % 4
			grid.add_color(black_blocks_locations[rand], 0, false)
			print(black_blocks_locations.pop_at(rand))
	
	
	for i in range (players.size()):
		var newLabel := preload("res://entities/UI/player_label.tscn").instantiate()
		#newLabel.playerName = "player %s" %(i+1)
		#newLabel.color = players[i].color
		#newLabel.active = i == playerSelected
		players[i].uiRef = newLabel
		players[i].numBlocks = floor((grid.size.x * grid.size.y) / players.size())
		if i == playerSelected: players[i].turn = true
		newLabel.playerRef = players[i]
		ui.add_child(newLabel)
		newLabel.takeLock.pressed.connect(func():
			if playerSelected == i:
				grid.add_color(players[i].lock, -1, true)
				lock(players[i].lock, false)
				players[i].lock = Vector2i(-1, -1)
				pass_turn()
			)
		newLabel.position = Vector2(0, newLabel.size.y * i)
		#newLabel.name = newLabel.playerName
	
	var tilesize := grid.tile_set.tile_size
	
	# instancia os botões e dá as funções para eles
	for i in range(grid.size.x):
		var newButton1 := Button.new()
		var newButton2 := Button.new()
		var x := (tilesize.x / 2 - 16) + grid.position.x + (tilesize.x * i)
		newButton1.position = Vector2(x, grid.position.y - 48)
		newButton1.size = Vector2(btnSize, btnSize)
		newButton1.pressed.connect(
			func():
				grid.translate_board(Enums.Axis.VERTICAL, i, Enums.Direction.DOWN)
				_change_disabbled_button(newButton2)
				pass_turn()
		)
		newButton1.text = "V"
		newButton1.tooltip_text = "translate column %s up" %(i + 1)
		
		newButton2.position = Vector2(x, grid.position.y + (grid.size.y * tilesize.y) + 16)
		newButton2.size = Vector2(btnSize, btnSize)
		newButton2.pressed.connect(
			func():
				grid.translate_board(Enums.Axis.VERTICAL, i, Enums.Direction.UP)
				_change_disabbled_button(newButton1)
				pass_turn()
		)
		newButton2.text = "^"
		newButton1.tooltip_text = "translate column %s down" %(i + 1)
		
		buttons.add_child(newButton1)
		buttons_ref[0].append(newButton1)
		button_locks[0].append(0)
		buttons.add_child(newButton2)
		buttons_ref[1].append(newButton2)
		button_locks[1].append(0)
	
	for i in range(grid.size.y):
		
		var newButton1 := Button.new()
		var newButton2 := Button.new()
		var y := (tilesize.y / 2 - 16) + grid.position.y + (tilesize.y * i)
		newButton1.position = Vector2(grid.position.x - 48, y)
		newButton1.size = Vector2(btnSize, btnSize)
		newButton1.pressed.connect(
			func():
				grid.translate_board(Enums.Axis.HORIZONTAL, i, Enums.Direction.RIGHT)
				_change_disabbled_button(newButton2)
				pass_turn()
		)
		newButton1.text = ">"
		newButton1.tooltip_text = "translate line %s down" %(i + 1)
		
		newButton2.position = Vector2(grid.position.x + (grid.size.x * tilesize.x) + 16, y)
		newButton2.size = Vector2(btnSize, btnSize)
		newButton2.pressed.connect(
			func():
				grid.translate_board(Enums.Axis.HORIZONTAL, i, Enums.Direction.LEFT)
				_change_disabbled_button(newButton1)
				pass_turn()
		)
		newButton2.text = "<"
		newButton1.tooltip_text = "translate line %s up" %(i + 1)
		
		buttons.add_child(newButton1)
		buttons_ref[2].append(newButton1)
		button_locks[2].append(0)
		buttons.add_child(newButton2)
		buttons_ref[3].append(newButton2)
		button_locks[3].append(0)
	
	playerSelected = randi_range(0, players.size() - 1)


func _change_disabbled_button(new:Button):
	if disabledButton != null: 
		disabledButton.disabled = false
	disabledButton = new
	disabledButton.disabled = true

func _unhandled_input(event:InputEvent):
	stateMachine._state_input(event)
	if event is InputEventKey and event.unicode == int('S'):
		win_layer.activate("teste", 2)

func pass_turn():
	turnos += 1
	players[playerSelected].uiRef.update_turn(false)
	
	playerSelected = (playerSelected + 1) % players.size()
	
	while !players[playerSelected].active:
		playerSelected = (playerSelected + 1) % players.size()
	
	players[playerSelected].uiRef.update_turn(true)
	
	for i in button_locks:
		print(i)

func _handle_setup_finished():
	print('mapa cheio')
	stateMachine.change_state("game")
	grid.grid_full.disconnect(_handle_setup_finished)

func _handle_end_game():
	for i in range(players.size()):
		if players[i].active:
			win_layer.activate(players[i].name, players[i].color)
			break

func _on_grid_block_out(id:int):
	print("%s out" %id)
	var i :int = 0
	
	# apesar da grande vantagem de usar a classe player, tenho esta desvantagem aqui 
	while players[i].color != id:
		i+=1
	
	players[i].numBlocks -= 1
	if players[i].numBlocks == 0:
		grid.add_color(players[i].lock, -1, true)
		lock(players[i].lock, false)
		players[i].disable()

func lock(pos:Vector2i, activate:bool) -> void:
	if activate:
		disabledButton = null
		players[playerSelected].lock = pos
		players[playerSelected].uiRef.takeLock.disabled = false
		button_locks[0][pos.x] += 1
		button_locks[1][pos.x] += 1
		button_locks[2][pos.y] += 1
		button_locks[3][pos.y] += 1
		
		buttons_ref[0][pos.x].disabled = true
		buttons_ref[1][pos.x].disabled = true
		buttons_ref[2][pos.y].disabled = true
		buttons_ref[3][pos.y].disabled = true
	else:
		players[playerSelected].lock = Vector2i(-1, -1)
		players[playerSelected].uiRef.takeLock.disabled = true
		button_locks[0][pos.x] -= 1
		
		if button_locks[0][pos.x] == 0 and buttons_ref[0][pos.x] != disabledButton:
			buttons_ref[0][pos.x].disabled = false
		button_locks[1][pos.x] -= 1
		if button_locks[1][pos.x] == 0 and buttons_ref[1][pos.x] != disabledButton:
			buttons_ref[1][pos.x].disabled = false
		button_locks[2][pos.y] -= 1
		if button_locks[2][pos.y] == 0 and buttons_ref[2][pos.y] != disabledButton:
			buttons_ref[2][pos.y].disabled = false
		button_locks[3][pos.y] -= 1
		if button_locks[3][pos.y] == 0 and buttons_ref[3][pos.y] != disabledButton:
			buttons_ref[3][pos.y].disabled = false
