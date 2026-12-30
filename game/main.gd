extends Node3D

const Run = preload("res://game/run.gd")
const Dungeon = preload("res://game/dungeon.gd")
const Hud = preload("res://game/hud.gd")
const MOVES: Dictionary[StringName, Vector2i] = {
	&"move_forward": Vector2i.UP,
	&"move_back": Vector2i.DOWN,
	&"move_left": Vector2i.LEFT,
	&"move_right": Vector2i.RIGHT,
}

var run := Run.new()
var dungeon := Dungeon.new()
var hud := Hud.new()
var result_seconds := 0.0
var _held: Dictionary[Key, Vector2i] = {}
var _direction := Vector2i.ZERO


func _ready() -> void:
	add_child(dungeon)
	dungeon.build(run)
	add_child(hud)
	hud.camera = dungeon.camera
	hud.run = run


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo:
		return
	if event.is_action_pressed(&"restart") or (finished() and event.is_action_pressed(&"play_again")):
		restart()
		return
	# A grid turn uses the newest held key. W and Up can be released independently.
	if event.pressed:
		for action in MOVES:
			if event.is_action(action):
				_direction = MOVES[action]
				_held[event.keycode] = _direction
				return
	elif _held.erase(event.keycode):
		_direction = Vector2i.ZERO if _held.is_empty() else _held.values().back()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_clear_movement()


func _clear_movement() -> void:
	_held.clear()
	_direction = Vector2i.ZERO


func finished() -> bool:
	return run.state != Run.State.READY and run.state != Run.State.PLAYING


func restart() -> void:
	_clear_movement()
	result_seconds = 0.0
	run = Run.new()
	hud.run = run


func _physics_process(delta: float) -> void:
	if finished():
		result_seconds += delta
		if result_seconds >= 8.0:
			restart()
	else:
		run.tick(delta, _direction)
	dungeon.animate(run)
	hud.queue_redraw()
