extends SceneTree

const Runner = preload("res://game/player/runner.gd")
const STEP := 1.0 / 60.0
var _runner: Runner
var _failed := false


func _initialize() -> void:
	_test.call_deferred()


func _check(ok: bool, description: String) -> void:
	if not ok:
		_failed = true
		push_error(description)


func _test() -> void:
	var floor_body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(30, 1, 20)
	collider.shape = shape
	floor_body.add_child(collider)
	floor_body.position.y = -0.5
	root.add_child(floor_body)
	_runner = preload("res://game/player/runner.tscn").instantiate() as Runner
	root.add_child(_runner)
	await physics_frame
	_check_bindings()
	await _check_motion()
	await _check_running_jump()
	await _check_jump_windows()
	await _check_reset()
	if not _failed:
		print("Tombie player movement checks passed")
	quit(1 if _failed else 0)


func _check_bindings() -> void:
	var buttons: Dictionary[JoyButton, StringName] = {
		JOY_BUTTON_DPAD_LEFT: &"move_left", JOY_BUTTON_DPAD_RIGHT: &"move_right",
		JOY_BUTTON_DPAD_UP: &"move_forward", JOY_BUTTON_A: &"jump",
		JOY_BUTTON_Y: &"restart", JOY_BUTTON_START: &"play_again",
	}
	for button in buttons:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = true
		_check(event.is_action_pressed(buttons[button]), "Gamepad binding for %s" % buttons[button])
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = -0.6
	_check(stick.is_action_pressed(&"move_left"), "Left stick steers left")
	stick.axis_value = 0.6
	_check(stick.is_action_pressed(&"move_right"), "Left stick steers right")


func _spawn(at: Vector3 = Vector3.ZERO) -> void:
	_runner.reset_at(at)
	for i in 2:
		_runner.move(Vector2.ZERO, false, STEP)
		await physics_frame
	_check(_runner.is_on_floor(), "Spawn settles on floor")


func _check_motion() -> void:
	await _spawn()
	_runner.move(Vector2.UP, false, STEP, PI / 2)
	_check(_runner.velocity.x < 0 and _runner.velocity.x > -Runner.SPEED, "Gradual start at camera yaw")
	for i in 14:
		await physics_frame
		_runner.move(Vector2.UP, false, STEP, PI / 2)
	_check(_runner.velocity.is_equal_approx(Vector3.LEFT * Runner.SPEED), "Camera-relative speed")
	for i in 20:
		await physics_frame
		_runner.move(Vector2(1, -1), false, STEP)
	_check(is_equal_approx(_runner.velocity.length(), Runner.SPEED), "No diagonal speed bonus")
	for i in 8:
		await physics_frame
		_runner.move(Vector2.ZERO, false, STEP)
	_check(_runner.velocity.is_zero_approx(), "Manual movement brakes to a stop")
	await _spawn()
	_runner.run_forward(0, true, STEP)
	await physics_frame
	_runner.move(Vector2.RIGHT, false, STEP)
	_check(_runner.velocity.x > 0 and _runner.velocity.x < Runner.ACCELERATION * STEP,
			"Airborne steering is weaker than ground acceleration")
	await physics_frame
	await _spawn()
	for i in 30:
		_runner.run_forward(1.0, false, STEP)
		await physics_frame
	_check(_runner.position.x > 1.0 and _runner.position.z < -1.0, "Right steering follows an arc")
	_check(is_equal_approx(_runner.velocity.length(), Runner.SPEED), "Steering keeps running speed")


func _check_running_jump() -> void:
	await _spawn()
	for i in 12:
		_runner.run_forward(0, false, STEP)
		await physics_frame
	var start := _runner.position
	var peak := 0.0
	for i in 60:
		_runner.run_forward(0, i == 0 or i == 3, STEP)
		await physics_frame
		peak = maxf(peak, _runner.position.y)
		if _runner.is_on_floor():
			break
	var distance := start.z - _runner.position.z
	_check(_runner.is_on_floor() and peak > 1.15 and peak < 1.32, "Jump lands without a double jump")
	_check(distance > 3.8 and distance < 4.3, "Repeatable running jump")
	print("Running jump: %.2f m high, %.2f m to landing" % [peak, distance])


func _check_jump_windows() -> void:
	# Run past the actual edge of the fixture, then jump inside and outside the grace window.
	for delay: int in [2, 10]:
		await _spawn(Vector3(0, 0, -8))
		for i in 36:
			_runner.run_forward(0, false, STEP)
			await physics_frame
			if not _runner.is_on_floor():
				break
		_check(not _runner.is_on_floor(), "Left the ledge")
		for i in delay:
			_runner.run_forward(0, false, STEP)
			await physics_frame
		_runner.run_forward(0, true, STEP)
		_check((_runner.velocity.y > 0) == (delay == 2), "Ledge jump after %d ticks" % delay)
		await physics_frame

	for press_tick: int in [15, 36]:
		await _spawn()
		var bounced := false
		for i in 48:
			_runner.move(Vector2.ZERO, i == 0 or i == press_tick, STEP)
			await physics_frame
			if i > 38 and _runner.velocity.y > 0:
				bounced = true
		_check(bounced == (press_tick == 36), "Only a late jump press carries through landing")


func _check_reset() -> void:
	await _spawn()
	for i in 5:
		_runner.run_forward(-1, i == 0 or i == 4, STEP)
		await physics_frame
	_runner.reset_at(Vector3.ZERO)
	_check(_runner.position == Vector3.ZERO and _runner.velocity == Vector3.ZERO, "Immediate reset")
	for i in 5:
		_runner.run_forward(0, false, STEP)
		await physics_frame
	_check(_runner.is_on_floor() and is_zero_approx(_runner.rotation.y), "Reset clears jump and steering")
