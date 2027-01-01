extends Node3D

## Standalone environment preview; the existing runner remains unchanged.
const Maze = preload("res://game/levels/maze_greybox.gd")
const Runner = preload("res://game/player/runner.gd")
const Minimap = preload("res://game/ui/nearby_minimap.gd")
const Layout = preload("res://game/levels/maze_layout.gd")
const GREYBOX = preload("res://game/levels/maze_greybox.tscn")
const RUNNER = preload("res://game/player/runner.tscn")
const MINIMAP = preload("res://game/ui/nearby_minimap.tscn")
const LAYOUTS: Array[Resource] = [
	preload("res://game/levels/first_maze_layout.tres"),
	preload("res://game/levels/second_maze_east.tres"),
	preload("res://game/levels/second_maze_upper.tres"),
]

var maze: Maze
var runner: Runner
var label: Label
var _layout_index := 0
var _seed := 0
var _running := false
var _finished := false


func _ready() -> void:
	maze = GREYBOX.instantiate() as Maze
	add_child(maze)
	runner = RUNNER.instantiate() as Runner
	add_child(runner)
	maze.exit_entered.connect(_on_exit)
	maze.dead_end_entered.connect(_on_dead_end)
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var map := MINIMAP.instantiate() as Minimap
	map.maze = maze
	map.target = runner
	canvas.add_child(map)
	label = Label.new()
	label.position = Vector2(20, 20)
	label.add_theme_font_size_override("font_size", 20)
	canvas.add_child(label)
	_reset()


func _reset() -> void:
	maze.build(LAYOUTS[_layout_index] as Layout, _seed)
	runner.reset_at(maze.spawn_position)
	runner.rotation.y = maze.spawn_yaw
	_running = false
	_finished = false
	label.text = "Greybox preview %d · variant %d\nW/start: run   A/D: steer   Space: jump   R: reset\n1/2/3: layout   V: mirror   Mouse: look" % [_layout_index + 1, posmod(_seed, 2)]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart"):
		_reset()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_3:
			_layout_index = event.keycode - KEY_1
			_reset()
		elif event.keycode == KEY_V:
			_seed += 1
			_reset()
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed(&"ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		runner.look(event.screen_relative * 0.0026)


func _physics_process(delta: float) -> void:
	if _finished:
		return
	var jump := Input.is_action_just_pressed(&"jump")
	var steer := Input.get_axis(&"move_left", &"move_right")
	if Input.is_action_pressed(&"move_forward") or steer != 0.0 or jump:
		_running = true
	if _running:
		runner.run_forward(steer, jump, delta)
	else:
		runner.move(Vector2.ZERO, false, delta)


func _on_exit(id: String, _body: Node3D) -> void:
	_running = false
	_finished = true
	label.text = "Exit %s reached. Preview only: R resets; 1/2/3 changes layout." % id


func _on_dead_end(_cell: Vector3i, _body: Node3D) -> void:
	_running = false
	_finished = true
	label.text = "Dead end reached. Preview only: R resets."
