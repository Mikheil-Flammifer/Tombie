extends SceneTree

const PLAYGROUND = preload("res://game/levels/movement_test.tscn")

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failed = true


func _run() -> void:
	var playground := PLAYGROUND.instantiate() as Node3D
	root.add_child(playground)
	await physics_frame
	await physics_frame
	var spawn := playground.get_node("Spawn") as Marker3D
	var world := playground.get_node("Environment/WorldCollision") as Node3D
	_check(spawn.position.is_equal_approx(Vector3(5, 0, 5)), "Spawn must be at floor level in the first corridor")
	_check(world.get_child_count() > 0, "Playground geometry must be generated")
	for child in world.get_children():
		var body := child as StaticBody3D
		_check(body != null, "Each playground box must be a static body")
		if body == null:
			continue
		_check(body.collision_layer == 1, "Playground boxes must use the World layer")
		_check(body.get_child_count() >= 2 and body.get_child(0) is CollisionShape3D,
				"Each playground box needs a direct collision shape")

	var space := playground.get_world_3d().direct_space_state
	_check(_hit(space, Vector3(5, 2, 5), Vector3(5, -1, 5)), "Spawn must have a solid floor")
	_check(_hit(space, Vector3(5, 1, 5), Vector3(0, 1, 5)), "The first corridor must have a solid wall")
	_check(not _hit(space, Vector3(5, 1, 5), Vector3(15, 1, 5)), "The first corridor must be clear")
	_check(_hit(space, Vector3(35, 2, 10), Vector3(35, 0.1, 10)), "The low jump block must collide")
	_check(not _hit(space, Vector3(45, 1, 23), Vector3(45, 1, 27)), "The narrow passage must remain open")
	playground.free()
	if not _failed:
		print("Movement playground checks passed")
	quit(1 if _failed else 0)


func _hit(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	return not space.intersect_ray(query).is_empty()
