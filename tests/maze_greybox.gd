extends SceneTree

const GREYBOX = preload("res://game/levels/maze_greybox.tscn")
const Greybox = preload("res://game/levels/maze_greybox.gd")
const MINIMAP = preload("res://game/ui/nearby_minimap.tscn")
const Minimap = preload("res://game/ui/nearby_minimap.gd")
const Layout = preload("res://game/levels/maze_layout.gd")
const SOURCES: Array[Resource] = [
	preload("res://game/levels/first_maze_layout.tres"),
	preload("res://game/levels/second_maze_east.tres"),
	preload("res://game/levels/second_maze_upper.tres"),
]

var _failed := false
var _exit_count := 0
var _dead_count := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failed = true


func _run() -> void:
	var maze := GREYBOX.instantiate() as Greybox
	root.add_child(maze)
	await physics_frame
	await physics_frame
	_check(maze.active_layout != null and maze.active_layout.validate().is_empty(), "Greybox has valid layout")
	var space := maze.get_world_3d().direct_space_state
	var ramp := maze.active_layout.cell_position(Vector3i(2, 1, -2))
	var low := _height(space, ramp + Vector3(0, 4, 2), ramp + Vector3(0, -4, 2))
	var high := _height(space, ramp + Vector3(0, 4, -2), ramp + Vector3(0, -4, -2))
	_check(high > low + 0.8, "Ramp must rise from low side to high side")
	var runner := CharacterBody3D.new()
	runner.collision_layer = 2
	runner.collision_mask = 1
	runner.floor_snap_length = 0.3
	var runner_shape := CapsuleShape3D.new()
	runner_shape.radius = 0.34
	runner_shape.height = 1.8
	var runner_collider := CollisionShape3D.new()
	runner_collider.shape = runner_shape
	runner_collider.position.y = 0.9
	runner.add_child(runner_collider)
	runner.position = Vector3(10, 0.1, -5)
	root.add_child(runner)
	for i in 180:
		runner.velocity = Vector3(0, maxf(runner.velocity.y - 22.0 / 60.0, -20.0), -3.0)
		runner.move_and_slide()
		await physics_frame
	_check(runner.position.z < -12.0 and runner.position.y > 1.0, "Runner can climb the ramp")
	runner.position = Vector3(10, 1.6, -15)
	runner.velocity = Vector3.ZERO
	for i in 180:
		runner.velocity = Vector3(0, maxf(runner.velocity.y - 22.0 / 60.0, -20.0), 3.0)
		runner.move_and_slide()
		await physics_frame
	_check(runner.position.z > -8.0 and runner.position.y < 0.4, "Runner can descend the ramp")
	runner.free()
	var player := CharacterBody3D.new()
	player.collision_layer = 2
	player.collision_mask = 1
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.8
	collider.shape = shape
	player.add_child(collider)
	player.position = maze.active_layout.cell_position(maze.active_layout.exits["east"]) + Vector3.UP
	maze.exit_entered.connect(_on_exit)
	maze.dead_end_entered.connect(_on_dead)
	root.add_child(player)
	await physics_frame
	await physics_frame
	_check(_exit_count == 1, "Exit reports its ID and player once on entry")
	player.position = maze.active_layout.cell_position(maze.active_layout.dead_ends[0]) + Vector3.UP
	await physics_frame
	await physics_frame
	_check(_dead_count == 1, "Dead-end area reports player entry")
	var map := MINIMAP.instantiate() as Minimap
	map.maze = maze
	map.target = player
	root.add_child(map)
	await process_frame
	_check(map.visible_cells().size() < maze.active_layout.cells.size(), "Minimap exposes only nearby cells")
	player.position = Vector3(1000, 0, 1000)
	_check(map.visible_cells().is_empty(), "Minimap updates as the player moves")
	map.free()
	player.free()
	for source: Layout in SOURCES:
		for seed in 2:
			maze.build(source, seed)
			await physics_frame
			await physics_frame
			for cell in maze.active_layout.cells:
				var point := maze.active_layout.cell_position(cell)
				var height := _height(space, point + Vector3.UP * 4, point + Vector3.DOWN * 4)
				_check(height > -5, "Every generated cell has a floor in each variant")
				_check(maze.has_node("TrapAnchor_%d_%d_%d" % [cell.x, cell.y, cell.z]), "Each cell has a trap anchor")
	maze.free()
	if not _failed:
		print("Maze greybox and nearby minimap checks passed")
	quit(1 if _failed else 0)


func _height(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> float:
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
	if hit.is_empty():
		_check(false, "Expected walkable floor")
		return -100.0
	var point: Vector3 = hit["position"]
	return point.y


func _on_exit(id: String, _body: Node3D) -> void:
	if id == "east":
		_exit_count += 1


func _on_dead(_cell: Vector3i, _body: Node3D) -> void:
	_dead_count += 1
