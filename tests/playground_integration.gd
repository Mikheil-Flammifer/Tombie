extends SceneTree

const Playground = preload("res://game/movement_playground.gd")
const COURSE = preload("res://game/movement_playground.tscn")
const SPAWN_YAW := -PI / 2.0
var _game: Playground
var _failed := false
var _clip_frames := 0
var _hidden_frames := 0
var _capture := ""


# Keep desktop mouse motion out of the repeatable route, including on capture.
class MouseFilter extends Node:
	func _input(event: InputEvent) -> void:
		if event is InputEventMouseMotion and event.device != 99:
			get_viewport().set_input_as_handled()


func _initialize() -> void:
	_test.call_deferred()


func _check(ok: bool, description: String) -> void:
	if not ok:
		_failed = true
		push_error(description)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _stick(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _button(button: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _snapshot() -> void:
	if _capture.is_empty():
		return
	var image := root.get_texture().get_image()
	image.resize(800, 500)
	var path := "res://builds/milestone-one/%s.png" % _capture
	_check(image.save_png(path) == OK, "Write " + path)
	_capture = ""


func _test() -> void:
	root.add_child(MouseFilter.new())
	if "--capture" in OS.get_cmdline_user_args():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://builds/milestone-one"))
		RenderingServer.frame_post_draw.connect(_snapshot)
	_game = COURSE.instantiate() as Playground
	root.add_child(_game)
	await _frames(10)
	_check(_game.find_children("*", "Camera3D", true, false).size() == 1, "Single camera")
	_check(root.get_camera_3d() == _game.rig.camera, "External rig is current")
	_check(_game.rig.target == _game.runner, "Rig targets the runner")
	_check_spawn()
	_check(_game.rig.arm.get_hit_length() < 2.5, "Spawn wall shortens the arm")
	_capture = "spawn"
	await _frames(3)
	print("Connected gamepads: ", Input.get_connected_joypads().size())
	await _check_look()
	await _check_gamepad()
	await _drive_course()
	_key(KEY_D, true)
	_key(KEY_R, true)
	await _frames(3)
	_key(KEY_R, false)
	_key(KEY_D, false)
	await _frames(12)
	_check_spawn()
	_capture = "restart"
	await _frames(2)
	print("Camera wall intersections: %d. Hidden runner frames: %d." % [_clip_frames, _hidden_frames])
	_check(_clip_frames == 0 and _hidden_frames == 0, "Unobstructed course")
	if not _failed:
		print("Integrated playground checks passed")
	quit(1 if _failed else 0)


func _check_spawn() -> void:
	_check(not _game.running and _game.runner.is_on_floor(), "Idle on floor")
	_check(_game.runner.global_position.distance_to(_game.spawn.global_position) < 0.01, "At Spawn")
	_check(_game.runner.velocity.is_zero_approx(), "No residual motion")
	_check(_game.runner.global_basis.z.dot(Vector3.LEFT) > 0.999, "Facing +X")
	_check(absf(angle_difference(_game.rig.get_horizontal_yaw(), SPAWN_YAW)) < 0.001, "Reset yaw")
	_check(_game.runner.model.visible, "Model restored")


func _check_look() -> void:
	_stick(JOY_AXIS_RIGHT_X, 1.0)
	await _frames(10)
	_stick(JOY_AXIS_RIGHT_X, 0.0)
	await _frames(28)
	var yaw := _game.rig.get_horizontal_yaw()
	var amount := _game.rig.stick_sensitivity * 10.0 / Engine.physics_ticks_per_second
	_check(absf(angle_difference(yaw, SPAWN_YAW - amount)) < 0.01, "One right-stick input path")
	_check(not _game.running, "Look alone does not launch a run")
	if DisplayServer.get_name() != "headless":
		var mouse := InputEventMouseMotion.new()
		mouse.device = 99
		mouse.screen_relative = Vector2(-100, 0)
		root.push_input(mouse)
		await _frames(30)
		var expected := yaw + 100.0 * _game.rig.mouse_sensitivity
		_check(absf(angle_difference(_game.rig.get_horizontal_yaw(), expected)) < 0.01, "One mouse input path")


func _check_gamepad() -> void:
	_game.restart()
	_stick(JOY_AXIS_LEFT_Y, -1.0)
	await _frames(12)
	_stick(JOY_AXIS_LEFT_Y, 0.0)
	_check(_game.running and _game.runner.velocity.x > 5.8, "Left stick starts running")
	_stick(JOY_AXIS_LEFT_X, 1.0)
	await _frames(12)
	_stick(JOY_AXIS_LEFT_X, 0.0)
	_check(_game.runner.velocity.z > 1.0, "Left stick steers right")
	_button(JOY_BUTTON_A, true)
	await _frames(5)
	_button(JOY_BUTTON_A, false)
	_check(_game.runner.velocity.y > 0.0, "Gamepad jump")
	_button(JOY_BUTTON_Y, true)
	await _frames(6)
	_button(JOY_BUTTON_Y, false)
	_check_spawn()


func _check_view() -> void:
	var camera := _game.rig.camera
	var focus := _game.runner.global_position + Vector3.UP
	var query := PhysicsRayQueryParameters3D.create(focus, camera.global_position, 1)
	if not root.world_3d.direct_space_state.intersect_ray(query).is_empty():
		_clip_frames += 1
	if not _game.runner.model.visible or not camera.is_position_in_frustum(focus):
		_hidden_frames += 1


func _until(axis: int, value: float, increasing: bool = true) -> void:
	for i in 180:
		var at := _game.runner.position[axis]
		if (at >= value if increasing else at <= value):
			return
		await physics_frame
		_check_view()
	var name := "X" if axis == Vector3.AXIS_X else "Z"
	_check(false, "Missed %s = %.2f at %s" % [name, value, _game.runner.position])


func _turn(code: Key, label: String) -> void:
	_key(code, true)
	# About a quarter turn at the camera's configured angular speed.
	var ticks := roundi(PI * 0.5 / _game.rig.stick_sensitivity * Engine.physics_ticks_per_second)
	for i in ticks:
		await physics_frame
		_check_view()
		if i == ticks / 2:
			_capture = label
	_key(code, false)
	print(label, " turn at ", _game.runner.position)


func _jump(label: String, height: float) -> void:
	var start := _game.runner.position
	var peak := 0.0
	_key(KEY_SPACE, true)
	for i in 60:
		await physics_frame
		_check_view()
		if i == 0:
			_key(KEY_SPACE, false)
		if i == 18:
			_capture = label
		peak = maxf(peak, _game.runner.position.y)
		if _game.runner.is_on_floor():
			if peak > 0.1:
				break
			# A key event can queue one tick before takeoff.
			start = _game.runner.position
	var distance := start.distance_to(_game.runner.position)
	print("%s jump from %s: %.2f m high, %.2f m to landing" % [label, start, peak, distance])
	_check(_game.runner.is_on_floor() and _game.runner.position.y < 0.02, "Landed beyond " + label)
	_check(peak > height and distance > 3.8 and distance < 4.3, "Cleared " + label)


func _drive_course() -> void:
	_key(KEY_W, true)
	await physics_frame
	_key(KEY_W, false)
	await _until(Vector3.AXIS_X, 12.0)
	_check(_game.rig.arm.get_hit_length() > 3.5, "Spring arm recovers in corridor")
	await _turn(KEY_D, "bend")
	await _until(Vector3.AXIS_Z, 17.0)
	_check(absf(_game.runner.position.x - 15.0) < 1, "Through first bend")
	await _turn(KEY_A, "junction")
	await _until(Vector3.AXIS_X, 32.0)
	_check(absf(_game.runner.position.z - 20.0) < 1, "Through junction into open room")
	_capture = "open"
	await _turn(KEY_A, "low_approach")
	await _until(Vector3.AXIS_Z, 12.0, false)
	_check(absf(_game.runner.position.x - 35.0) < 0.8, "In line with low block")
	await _jump("low", 0.6)
	await _turn(KEY_D, "crossing")
	await _until(Vector3.AXIS_X, 42.0)
	await _turn(KEY_D, "high_approach")
	await _until(Vector3.AXIS_Z, 8.0)
	_check(absf(_game.runner.position.x - 45.0) < 0.8, "In line with high block")
	await _jump("high", 0.8)
	await _until(Vector3.AXIS_Z, 22.0)
	_capture = "narrow"
	await _until(Vector3.AXIS_Z, 28.5)
	_check(absf(_game.runner.position.x - 45.0) < 0.8, "Through the 2 m gap")
	_check(_game.running and _game.runner.velocity.z > 5.8, "Running freely after passage")
