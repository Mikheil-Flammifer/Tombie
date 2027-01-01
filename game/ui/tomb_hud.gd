extends Node2D

const Maze = preload("res://game/levels/tomb.gd")
const EscapeRun = preload("res://game/core/escape_run.gd")
const GOLD := Color("e4c58e")
const MINT := Color("accac9")
const IVORY := Color("ede9de")
const INK := Color("14171be0")
const MAP_CENTER := Vector2(1117, 637)
const TILE := 10.0

var run: EscapeRun
var _maze: Maze
var _runner: Node3D
var _pickups: Array[Area3D] = []
var _text := ""
var _time := 0.0


func setup(maze: Maze, runner: Node3D, pickups: Array[Area3D]) -> void:
	_maze = maze
	_runner = runner
	_pickups = pickups


func notice(message: String) -> void:
	_text = message
	_time = 1.6


func _process(delta: float) -> void:
	_time -= delta
	queue_redraw()


func _label(value: String, center: Vector2, size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var pos := (center + Vector2(-width * 0.5, size * 0.34)).round()
	draw_string(font, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _diamond(p: Vector2, r: float, color: Color) -> void:
	draw_colored_polygon([p + Vector2.UP * r, p + Vector2.RIGHT * r * 0.76,
			p + Vector2.DOWN * r, p + Vector2.LEFT * r * 0.76], color)


func _point(world: Vector3) -> Vector2:
	var offset := world - _maze.cell_position(6, 6)
	return MAP_CENTER + Vector2(offset.x, offset.z) * (TILE / Maze.CELL)


func _map() -> void:
	draw_rect(Rect2(1044, 564, 146, 146), INK)
	draw_rect(Rect2(1044, 564, 146, 146), Color("dfbe8055"), false, 1)
	for y in Maze.MAP.size():
		for x in Maze.MAP[y].length():
			if Maze.MAP[y][x] != "#":
				var center := _point(_maze.cell_position(x, y))
				draw_rect(Rect2(center - Vector2.ONE * TILE / 2, Vector2.ONE * TILE), Color("75747e"))
	_diamond(_point(_maze.gate), 7, MINT)
	for area in _pickups:
		if area.visible:
			_diamond(_point(area.position), 6, GOLD)
	var p := _point(_runner.position)
	var forward := Vector2.UP.rotated(-_runner.rotation.y)
	var right := forward.rotated(PI / 2)
	draw_circle(p, 8, INK)
	draw_colored_polygon([p + forward * 9, p - forward * 5 + right * 5, p - forward * 5 - right * 5], IVORY)


func _draw() -> void:
	if run == null:
		return
	var seconds := ceili(run.remaining)
	draw_rect(Rect2(38, 32, 216, 62), INK)
	draw_rect(Rect2(38, 32, 3, 62), GOLD)
	for i in run.required:
		var pos := Vector2(65 + i * 23, 63)
		_diamond(pos, 13, GOLD)
		if i >= run.collected:
			_diamond(pos, 9, INK)
	_label("RELICS   %d / %d" % [run.collected, run.required], Vector2(189, 63), 16, IVORY)
	draw_rect(Rect2(573, 32, 134, 55), INK)
	_label("%02d:%02d" % [seconds / 60, seconds % 60], Vector2(640, 59), 28, GOLD if seconds < 16 else IVORY)
	draw_rect(Rect2(1071, 32, 171, 55), INK)
	_label("SCORE", Vector2(1119, 59), 15, GOLD)
	_label("%05d" % run.score, Vector2(1191, 59), 21, IVORY)
	_map()
	if run.finished():
		draw_rect(Rect2(0, 0, 1280, 800), Color("080c17b6"))
		draw_rect(Rect2(373, 277, 534, 246), INK)
		var won := run.state == EscapeRun.State.ESCAPED
		_label("TOMB ESCAPED" if won else "TIME’S UP", Vector2(640, 338), 40, GOLD)
		_label("%d points" % run.score, Vector2(640, 405), 28, IVORY)
		_label("Enter   /   Play again", Vector2(640, 474), 19, MINT)
	elif run.state == EscapeRun.State.READY:
		draw_rect(Rect2(304, 688, 672, 84), INK)
		var goal := "Find three gold relics and reach the iron gate"
		_label(_text if _time > 0 and _text != "" else goal, Vector2(640, 712), 21, GOLD)
		_label("W   Run    •    A / D   Steer    •    Space   Jump    •    R   Restart    •    F3   Lighting", Vector2(640, 747), 16, IVORY)
	elif _time > 0 and _text != "":
		draw_rect(Rect2(422, 708, 436, 54), INK)
		_label(_text, Vector2(640, 735), 20, GOLD)
