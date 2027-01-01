extends SceneTree

const RIG = preload("res://game/camera/camera_rig.tscn")
const RigScript = preload("res://game/camera/camera_rig.gd")

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failed = true


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _run() -> void:
	var target := Node3D.new()
	root.add_child(target)
	var rig := RIG.instantiate() as RigScript
	rig.target = target
	root.add_child(rig)
	await _frames(10)
	_check(rig.global_position.distance_to(Vector3(0, 1.6, 0)) < 0.01, "Camera starts at target height")
	target.position.x = 4.0
	await _frames(1)
	_check(rig.position.x > 0.0 and rig.position.x < 4.0, "Follow must be smooth")
	await _frames(60)
	_check(absf(rig.position.x - 4.0) < 0.01, "Camera follows a moving target")
	rig.apply_mouse_look(Vector2(100, 100000))
	await _frames(60)
	_check(rig.get_horizontal_yaw() < -0.2, "Mouse changes horizontal yaw")
	_check(absf(rig.pivot.rotation.x - rig.minimum_pitch) < 0.01, "Pitch is clamped")
	var before := rig.get_horizontal_yaw()
	rig.apply_stick_look(Vector2(-1, 0), 0.5)
	await _frames(60)
	_check(rig.get_horizontal_yaw() > before + 1.0, "Stick input changes yaw")
	rig.reset_view()
	await _frames(4)

	var wall := StaticBody3D.new()
	wall.collision_layer = 1
	var shape := BoxShape3D.new()
	shape.size = Vector3(8, 5, 0.4)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	wall.add_child(collision)
	wall.position = Vector3(4, 1.6, 1.5)
	root.add_child(wall)
	await _frames(20)
	var blocked := rig.arm.get_hit_length()
	_check(blocked < 2.0, "Wall shortens the spring arm")
	wall.free()
	await _frames(2)
	_check(rig.arm.spring_length < 3.5, "Camera does not recover its full distance instantly")
	await _frames(120)
	_check(rig.arm.get_hit_length() > 3.5, "Camera recovers after wall removal")
	# Turn the view by 90 degrees and place a wall behind that new heading.
	var corner_wall := StaticBody3D.new()
	corner_wall.collision_layer = 1
	var corner_shape := BoxShape3D.new()
	corner_shape.size = Vector3(0.4, 5, 8)
	var corner_collision := CollisionShape3D.new()
	corner_collision.shape = corner_shape
	corner_wall.add_child(corner_collision)
	corner_wall.position = Vector3(2.5, 1.6, 0)
	root.add_child(corner_wall)
	rig.reset_view(-PI / 2.0)
	await _frames(20)
	_check(rig.arm.get_hit_length() < 2.0, "Wall collision works after a 90-degree turn")
	corner_wall.free()
	await _frames(120)
	_check(rig.arm.get_hit_length() > 3.5, "Camera recovers after turning away from a wall")
	target.free()
	rig.free()
	if not _failed:
		print("Camera rig checks passed")
	quit(1 if _failed else 0)
