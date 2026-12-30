extends Node3D

const Run = preload("res://game/run.gd")
const Dungeon = preload("res://game/dungeon.gd")
const Hud = preload("res://game/hud.gd")
const MOVES = {
	KEY_W: Vector2i.UP, KEY_UP: Vector2i.UP,
	KEY_S: Vector2i.DOWN, KEY_DOWN: Vector2i.DOWN,
	KEY_A: Vector2i.LEFT, KEY_LEFT: Vector2i.LEFT,
	KEY_D: Vector2i.RIGHT, KEY_RIGHT: Vector2i.RIGHT,
}

var run := Run.new()
var dungeon := Dungeon.new()
var hud := Hud.new()
var held: Array[Key] = []
var result_seconds := 0.0


func _ready():
	add_child(dungeon)
	dungeon.build(run)
	add_child(hud)
	hud.camera = dungeon.camera
	hud.run = run


func _input(event):
	if not event is InputEventKey or event.echo:
		return
	if event.pressed and (event.keycode == KEY_R or (event.keycode == KEY_ENTER and finished())):
		restart()
	if event.keycode in MOVES:
		held.erase(event.keycode)
		if event.pressed:
			held.append(event.keycode)


func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		held.clear()


func finished() -> bool:
	return run.state != Run.State.READY and run.state != Run.State.PLAYING


func restart():
	held.clear()
	result_seconds = 0.0
	run = Run.new()
	hud.run = run


func _physics_process(delta):
	if finished():
		result_seconds += delta
		if result_seconds >= 8.0:
			restart()
	else:
		run.tick(delta, Vector2i.ZERO if held.is_empty() else MOVES[held.back()])
	dungeon.animate(run)
	hud.queue_redraw()
