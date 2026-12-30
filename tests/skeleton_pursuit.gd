extends SceneTree

const Preview = preload("res://tests/chase_preview.gd")
const COURSE = preload("res://tests/chase_preview.tscn")
var _course: Preview
var _catches := 0
var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failed = true
		push_error(message)


func _on_caught(target: Node3D) -> void:
	_catches += 1
	_check(target == _course.runner, "Catch identifies the assigned runner")
	_check(not _course.pursuer.is_physics_processing(), "Stopped before emitting")


func _run() -> void:
	_course = COURSE.instantiate() as Preview
	root.add_child(_course)
	var guard := _course.pursuer
	guard.caught.connect(_on_caught)
	_check(guard.collision_layer == 4 and guard.collision_mask == 1, "Enemy only collides with World")
	var clip := guard.animation.get_animation(&"Chase")
	_check(clip.loop_mode == Animation.LOOP_LINEAR and clip.length > 0.5, "Looping Blender chase")
	await _uphill()
	await _downhill()
	await _blocked()
	await _retarget()
	await _restart()
	if not _failed:
		print("Skeleton chase checks passed")
	quit(1 if _failed else 0)


func _uphill() -> void:
	var guard := _course.pursuer
	var turned := false
	var climbing := false
	var held_up := false
	for i in 360:
		await physics_frame
		var p := guard.position
		if p.z < -2.5 and absf(p.x) < 2.2:
			turned = true
		if p.z < -8.5 and p.z > -11.5 and p.y > 0.2 and p.y < 1.4:
			climbing = true
		if _course.runner.position.z < -17.0 and absf(_course.runner.get_real_velocity().z) < 0.1:
			held_up = true
		if _catches:
			break
	_check(turned and climbing and guard.position.y > 1.45, "Turn and climb the actual ramp")
	_check(held_up and _catches == 1, "Free running stays ahead until the runner hits the wall")
	_check(guard.position.distance_to(_course.runner.position) <= guard.catch_distance, "In range")
	var stopped := guard.position
	for i in 50:
		await physics_frame
	_check(_catches == 1 and guard.position == stopped, "A catch fires once and stops movement")


func _downhill() -> void:
	# Reverse the route, rotate and translate the entire fixture, and change pace.
	_course.set_physics_process(false)
	_course.transform = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(13, 4, -7))
	_course.runner.reset_at(Vector3(-9, 0, 0))
	var guard := _course.pursuer
	guard.chase_speed = 4.0
	guard.catch_distance = 0.65
	var start := _course.global_transform.translated_local(Vector3(0, 1.5, -15))
	guard.start_chase(_course.runner, _course.grid.next_waypoint, start)
	_check(guard.velocity.is_zero_approx(), "Reset clears momentum")
	var descending := false
	for i in 440:
		await physics_frame
		if i == 31:
			_check(absf(guard.position.z + 13.0) < 0.15, "Tunable chase speed")
		if guard.position.z > -11.5 and guard.position.z < -8.5 and guard.is_on_floor():
			descending = true
		if _catches == 2:
			break
	_check(descending and _catches == 2, "Follow the descending ramp and reverse bend")
	_check(guard.position.distance_to(_course.runner.position) <= 0.65, "Tunable catch range")


func _blocked() -> void:
	_course.transform = Transform3D.IDENTITY
	var guard := _course.pursuer
	guard.catch_distance = 2.0
	# A direct path provider must still respect the solid wall at z = -2.5.
	var direct := func(_from: Vector3, to: Vector3) -> Vector3: return to
	_course.runner.reset_at(Vector3(-5, 0, -3.3))
	var start := Transform3D(Basis.IDENTITY, Vector3(-5, 0, -1.6))
	guard.start_chase(_course.runner, direct, start)
	for i in 24:
		await physics_frame
	_check(guard.position.z > -2.5 and _catches == 2, "Cannot reach or catch through a thin wall")
	guard.stop_chase()
	var point := guard.position
	_course.runner.reset_at(Vector3(-5, 0, -1.6))
	await physics_frame
	_check(_catches == 2 and guard.position == point, "Session can cancel without a catch")
	var missing := _course.grid.next_waypoint(point, Vector3(0, 0, -25))
	_check(not missing.is_finite(), "No route outside the grid")


func _retarget() -> void:
	var guard := _course.pursuer
	var target := Node3D.new()
	_course.add_child(target)
	target.position = Vector3(0, 1.5, -15)
	var start := Transform3D(Basis.IDENTITY, Vector3(-5, 0, 0))
	guard.start_chase(target, _course.grid.next_waypoint, start)
	for i in 10:
		await physics_frame
	_check(guard.velocity.x > 0.0, "Chases toward the bend")
	target.position = Vector3(-10, 0, 0)
	for i in 5:
		await physics_frame
	_check(guard.velocity.x < 0.0, "Changing the destination replaces the route")
	target.free()
	for i in 3:
		await physics_frame
	_check(not guard.is_physics_processing() and _catches == 2, "Freed target ends pursuit safely")


func _restart() -> void:
	var guard := _course.pursuer
	guard.catch_distance = 1.05
	guard.chase_speed = 5.2
	_course.set_physics_process(true)
	var restart := InputEventAction.new()
	restart.action = &"restart"
	restart.pressed = true
	root.push_input(restart)
	_check(not _course.finished and guard.position == Vector3(-10, 0, 0), "Restart at spawn")
	for i in 360:
		await physics_frame
	_check(_catches == 3 and _course.finished, "Replaying rearms exactly one catch")
