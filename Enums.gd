extends Node

enum Colors{
	GRAY = -1,
	BLACK,
	RED,
	ORANGE,
	YELLOW,
	GREEN,
	TEAL,
	BLUE,
	PURPLE,
	PINK
}

enum Axis{
	HORIZONTAL = 1,
	VERTICAL
}

enum Direction{
	RIGHT = 1,
	DOWN = 1,
	LEFT = 2,
	UP = 2
}

var colorsArray: Array[Color] = [
	Color.BLACK,
	Color(1, 0, 0),
	Color(1, 0.4, 0),
	Color(1, 0.84, 0),
	Color(0.71, 1, 0),
	Color(0, 1, 0.56),
	Color(0, 0.58, 1),
	Color(0.28, 0, 1),
	Color(1, 0, 0.86)
	]
