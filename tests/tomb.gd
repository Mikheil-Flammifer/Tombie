extends SceneTree

const Tomb = preload("res://game/tomb.gd")
const EscapeRun = preload("res://game/core/escape_run.gd")
const Maze = preload("res://game/levels/tomb.gd")

var _game: Tomb
var _failed := false


func _initialize() -> void:
	_test.call_deferred()


func _check(ok: bool, description: String) -> void:
	if not ok:
		_failed = true
		push_error(description)


func _walk_to(x: int, y: int) -> void:
	var goal := _game.maze.cell_position(x, y)
	var offset := goal - _game.runner.position
	_game.runner.rotation.y = atan2(-offset.x, -offset.z)
	Input.action_press(&"move_forward")
	var steps := ceili(offset.length() / 6.0 * Engine.physics_ticks_per_second) + 8
	for i in steps:
		await physics_frame
		if _game.runner.position.distance_to(goal) < 0.08 or _game.run.finished():
			break
	Input.action_release(&"move_forward")
	if not _game.run.finished():
		_check(_game.runner.position.distance_to(goal) < 0.08, "Blocked on way to %s" % goal)


func _test() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	_game = scene.instantiate() as Tomb
	if not _game:
		push_error("The third-person maze should be the default scene")
		quit(1)
		return
	root.add_child(_game)
	for i in 4:
		await physics_frame
	_check(_game.run.remaining == 120 and _game.runner.is_on_floor(), "Idle spawn on the floor")
	_check(_game.runner.model.visible, "Runner in view")
	Input.action_press(&"jump")
	await physics_frame
	Input.action_release(&"jump")
	for i in 18:
		await physics_frame
	_check(_game.runner.position.y > 1, "Jump clears one metre")
	for i in 32:
		await physics_frame
	_check(_game.runner.is_on_floor(), "Lands on the floor")
	Input.action_press(&"move_right")
	for i in 40:
		await physics_frame
	var x := _game.runner.position.x
	_check(x > 1.8 and x < Maze.CELL / 2, "Wall stops the runner")
	_game.runner.rotation.y = PI / 2
	for i in 3:
		await physics_frame
	_check(_game.runner.arm.get_hit_length() < _game.runner.arm.spring_length, "Camera avoids walls")
	_game.restart()
	await physics_frame
	Input.action_release(&"move_right")
	await physics_frame
	_check(_game.run.state == EscapeRun.State.READY, "Restart discards held input")
	var locked := EscapeRun.new(3)
	locked.advance(1, true)
	locked.try_escape()
	_check(locked.state == EscapeRun.State.PLAYING, "Locked gate")
	# Traverse both branches using the same camera-relative movement as the player.
	for cell: Vector2i in [Vector2i(6, 7), Vector2i(5, 7), Vector2i(5, 5), Vector2i(2, 5),
			Vector2i(5, 5), Vector2i(5, 7), Vector2i(7, 7), Vector2i(7, 5), Vector2i(10, 5),
			Vector2i(9, 5), Vector2i(9, 3), Vector2i(11, 3), Vector2i(11, 1), Vector2i(6, 1)]:
		await _walk_to(cell.x, cell.y)
		if _failed:
			quit(1)
			return
	_check(_game.run.collected == 3, "Collected each relic exactly once")
	_check(_game.run.state == EscapeRun.State.ESCAPED, "Reached the gate")
	var score := _game.run.score
	_game.run.try_escape()
	_check(score > 800 and score == _game.run.score, "Escape bonus awarded once")
	print("Tomb route: %d relics, %d points, %.2f seconds left" % [
			_game.run.collected, score, _game.run.remaining])
	_game.restart()
	for area in _game.pickups:
		_check(area.visible, "Restart restores every relic")
	_game.run.advance(120, true)
	_check(_game.run.state == EscapeRun.State.TIME_UP, "Timeout")
	_game._physics_process(8)
	_check(_game.run.state == EscapeRun.State.READY and _game.run.score == 0, "Booth handoff")
	if not _failed:
		print("Tombie third-person checks passed")
	quit(1 if _failed else 0)
