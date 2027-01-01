extends Node3D

const Maze = preload("res://game/levels/tomb.gd")
const Runner = preload("res://game/player/runner.gd")
const UndergroundLighting = preload("res://game/lighting/underground_lighting.gd")
const HUD = preload("res://game/ui/tomb_hud.gd")
const EscapeRun = preload("res://game/core/escape_run.gd")
const Relic = preload("res://game/interactables/relic.gd")
const TRIGGER = preload("res://game/interactables/player_trigger.tscn")

@onready var maze: Maze = $Maze
@onready var runner: Runner = $Runner
@onready var lighting: UndergroundLighting = $Lighting
@onready var hud: HUD = $HUD
var run: EscapeRun
var pickups: Array[Area3D] = []
var _result_time := 0.0
var _wait_for_release := false


func _ready() -> void:
	lighting.bind_actor(runner.model)
	for center in maze.relics:
		var area := TRIGGER.instantiate() as Area3D
		area.position = center + Vector3.UP
		var shape: BoxShape3D = area.get_node("CollisionShape3D").shape
		shape.size = Vector3(1.75, 2.8, 1.75)
		area.add_child(Relic.new())
		area.body_entered.connect(_collect.bind(area))
		add_child(area)
		pickups.append(area)
	hud.setup(maze, runner, pickups)
	restart()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _collect(body: Node3D, area: Area3D) -> void:
	if body == runner and area.visible and run.state == EscapeRun.State.PLAYING:
		area.hide()
		run.collect()
		hud.notice("Gate unlocked" if run.collected == run.required else "Relic found   +100")


func restart() -> void:
	run = EscapeRun.new(pickups.size())
	_result_time = 0.0
	_wait_for_release = _start_input_held()
	runner.reset_at(maze.spawn)
	_update_lighting()
	for area in pickups:
		area.show()
	hud.run = run
	hud.notice("")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_F3 and event.pressed and not event.echo:
		lighting.set_low_power(lighting.key.shadow_enabled)
		hud.notice("Standard lighting" if lighting.key.shadow_enabled else "Low-power lighting")
	elif event.is_action_pressed(&"restart") or (run.finished() and event.is_action_pressed(&"play_again")):
		restart()
	elif event.is_action_pressed(&"ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not run.finished():
		runner.look(event.screen_relative * 0.0026)


func _start_input_held() -> bool:
	return (Input.is_action_pressed(&"move_forward") or Input.is_action_pressed(&"jump")
			or Input.is_action_pressed(&"move_left") or Input.is_action_pressed(&"move_right"))


func _update_lighting() -> void:
	lighting.rotation.y = runner.rotation.y
	lighting.follow(runner.global_position, 0.0)


func _physics_process(delta: float) -> void:
	if run.finished():
		_result_time += delta
		if _result_time >= 8.0:
			restart()
		return
	if _wait_for_release:
		_wait_for_release = _start_input_held()
		runner.move(Vector2.ZERO, false, delta)
		return
	var look := Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down")
	runner.look(look * delta * 2.4)
	var jump := Input.is_action_just_pressed(&"jump")
	var steer := Input.get_axis(&"move_left", &"move_right")
	run.advance(delta, Input.is_action_pressed(&"move_forward") or steer != 0.0 or jump)
	if run.state == EscapeRun.State.READY:
		runner.move(Vector2.ZERO, false, delta)
		_update_lighting()
		return
	if run.finished():
		return
	runner.run_forward(steer, jump, delta)
	_update_lighting()
	if runner.position.distance_to(maze.gate) < 2.3:
		run.try_escape()
		if not run.finished():
			hud.notice("Collect all three relics to open the gate")
