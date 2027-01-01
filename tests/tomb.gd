extends SceneTree

const Tomb = preload("res://game/tomb.gd")
const EscapeRun = preload("res://game/core/escape_run.gd")
const Maze = preload("res://game/levels/tomb.gd")
const Runner = preload("res://game/player/runner.gd")

var _game: Tomb
var _failed := false


func _initialize() -> void:
	_test.call_deferred()


func _check(ok: bool, description: String) -> void:
	if not ok:
		_failed = true
		push_error(description)


func _steer_to(x: int, y: int) -> void:
	var goal := _game.maze.cell_position(x, y)
	var runner := _game.runner
	var radius := 0.5 if Maze.MAP[y][x] == "G" else 2.0
	var seconds := runner.position.distance_to(goal) / Runner.SPEED + 1.0
	# Start turning before the cell center, allowing space for the running turn.
	for i in ceili(seconds * Engine.physics_ticks_per_second):
		var offset := goal - runner.position
		if offset.length() < radius or _game.run.finished():
			break
		var error := angle_difference(runner.rotation.y, atan2(-offset.x, -offset.z))
		Input.action_release(&"move_left")
		Input.action_release(&"move_right")
		if absf(error) > 0.02:
			Input.action_press(&"move_left" if error > 0 else &"move_right", minf(1.0, absf(error) * 2.5))
		await physics_frame
	Input.action_release(&"move_left")
	Input.action_release(&"move_right")
	if not _game.run.finished():
		_check(runner.position.distance_to(goal) < radius, "Blocked at %s on way to %s" % [runner.position, goal])


func _check_crypt() -> void:
	_check(_game.find_children("*", "DirectionalLight3D", true, false).is_empty(), "Underground maze has no sun")
	_check(_game.find_children("*", "WorldEnvironment", true, false).size() == 1, "One crypt environment")
	var floors: Dictionary[Vector2i, bool] = {}
	var gates := 0
	var statues := 0
	for piece: Node3D in _game.maze.get_children():
		if piece.scene_file_path == Maze.EXIT.resource_path:
			gates += 1
			_check(piece.position.distance_to(_game.maze.gate) < 1.1, "Gate visual and escape point separated")
		if piece.scene_file_path == Maze.WARDEN.resource_path:
			statues += 1
		if piece.scene_file_path in [Maze.BAY.resource_path, Maze.CROSSING.resource_path]:
			var offset := (piece.position - _game.maze.cell_position(0, 0)) / Maze.CELL
			var cell := Vector2i(roundi(offset.x), roundi(offset.z))
			_check(not floors.has(cell), "Overlapping floor at %s" % cell)
			floors[cell] = true
	_check(gates == 1 and statues > 0, "Missing gate or wardens")
	for y in Maze.MAP.size():
		for x in Maze.MAP[y].length():
			_check(floors.has(Vector2i(x, y)) == (Maze.MAP[y][x] != "#"), "Map and crypt floors differ")
	var toggle := InputEventKey.new()
	toggle.keycode = KEY_F3
	toggle.pressed = true
	root.push_input(toggle, true)
	_check(not _game.lighting.key.shadow_enabled and is_equal_approx(root.scaling_3d_scale, 0.8), "Low power")
	root.push_input(toggle, true)
	_check(_game.lighting.key.shadow_enabled and is_equal_approx(root.scaling_3d_scale, 1.0), "Standard lighting")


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
	_check_crypt()
	Input.action_press(&"jump")
	await physics_frame
	Input.action_release(&"jump")
	for i in 18:
		await physics_frame
	_check(_game.runner.position.y > 1, "Jump clears one metre")
	for i in 32:
		await physics_frame
	_check(_game.runner.is_on_floor(), "Lands on the floor")
	_check(_game.runner.position.z < -3.0, "Run continues after releasing jump")
	_game.restart()
	Input.action_press(&"move_forward")
	await physics_frame
	Input.action_release(&"move_forward")
	Input.action_press(&"move_back")
	for i in 12:
		await physics_frame
	Input.action_release(&"move_back")
	_check(is_equal_approx(_game.runner.velocity.z, -Runner.SPEED), "Back input cannot brake or reverse")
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
	Input.action_press(&"move_forward")
	await physics_frame
	Input.action_release(&"move_forward")
	# Loop around the outside corridors to avoid reversing on a relic.
	for cell: Vector2i in [Vector2i(6, 7), Vector2i(5, 7), Vector2i(5, 5), Vector2i(1, 5),
			Vector2i(1, 9), Vector2i(3, 9), Vector2i(3, 11), Vector2i(9, 11),
			Vector2i(9, 9), Vector2i(11, 9), Vector2i(11, 5),
			Vector2i(9, 5), Vector2i(9, 3), Vector2i(11, 3), Vector2i(11, 1), Vector2i(6, 1)]:
		await _steer_to(cell.x, cell.y)
		if _failed:
			quit(1)
			return
	_check(_game.run.collected == 3, "Collected each relic exactly once")
	_check(_game.lighting.position.distance_to(_game.runner.position) < 0.05, "Lighting follows the runner")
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
