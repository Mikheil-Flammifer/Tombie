extends SceneTree

const GREYBOX = preload("res://game/levels/maze_greybox.tscn")
const Greybox = preload("res://game/levels/maze_greybox.gd")
const Layout = preload("res://game/levels/maze_layout.gd")
const SOURCES: Array[Resource] = [
	preload("res://game/levels/first_maze_layout.tres"),
	preload("res://game/levels/second_maze_east.tres"),
	preload("res://game/levels/second_maze_upper.tres"),
]

var _failed := false
var _routes := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var maze := GREYBOX.instantiate() as Greybox
	root.add_child(maze)
	var body := CharacterBody3D.new()
	body.collision_layer = 2
	body.collision_mask = 1
	body.floor_snap_length = 0.3
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.8
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 0.9
	body.add_child(collider)
	root.add_child(body)
	for source: Layout in SOURCES:
		for seed in 2:
			maze.build(source, seed)
			await physics_frame
			await physics_frame
			for cell in maze.active_layout.cells:
				for neighbor in maze.active_layout.neighbors(cell):
					await _traverse(maze, body, cell, neighbor, seed)
	body.free()
	maze.free()
	if not _failed:
		print("Maze traversal checks passed: %d directed links" % _routes)
	quit(1 if _failed else 0)


func _traverse(maze: Greybox, body: CharacterBody3D, start: Vector3i, end: Vector3i, seed: int) -> void:
	var from := maze.active_layout.cell_position(start)
	var to := maze.active_layout.cell_position(end)
	var query := PhysicsRayQueryParameters3D.create(from + Vector3.UP * 4, from + Vector3.DOWN * 4, 1)
	var hit := maze.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		push_error("No floor at %s" % start)
		_failed = true
		return
	var floor_position: Vector3 = hit["position"]
	body.position = Vector3(from.x, floor_position.y + 0.05, from.z)
	body.velocity = Vector3.ZERO
	var direction := Vector3(to.x - from.x, 0, to.z - from.z).normalized()
	var arrived := false
	for i in 120:
		body.velocity = Vector3(direction.x * 4.0, maxf(body.velocity.y - 22.0 / 60.0, -20.0), direction.z * 4.0)
		body.move_and_slide()
		await physics_frame
		if Vector2(body.position.x - to.x, body.position.z - to.z).length() < 0.4:
			arrived = true
			break
	_routes += 1
	if not arrived:
		push_error("Blocked link %s -> %s (seed %d) at %s" % [start, end, seed, body.position])
		_failed = true
