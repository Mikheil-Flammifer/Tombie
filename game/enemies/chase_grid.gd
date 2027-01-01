extends RefCounted

## Adapts a grid of single-floor XZ columns to the pursuer's world-space path API.
var _maze: Node3D
var _size: float
var _shortest_path: Callable
var _columns: Dictionary[Vector2i, Vector3i] = {}
var _route: Array[Vector3i] = []


func _init(maze: Node3D, cells: Array[Vector3i], cell_size: float, shortest_path: Callable) -> void:
	_maze = maze
	_size = cell_size
	_shortest_path = shortest_path
	for cell in cells:
		_columns[Vector2i(cell.x, cell.z)] = cell


func _column(world: Vector3) -> Vector2i:
	var local := _maze.to_local(world)
	return Vector2i(roundi(local.x / _size), roundi(local.z / _size))


func next_waypoint(from: Vector3, target: Vector3) -> Vector3:
	if not is_instance_valid(_maze) or not _shortest_path.is_valid():
		return Vector3.INF
	var start := _column(from)
	var end := _column(target)
	if not _columns.has(start) or not _columns.has(end):
		return Vector3.INF
	if start == end:
		return target

	var source := _columns[start]
	var destination := _columns[end]
	# Keep the route while the runner stays in its cell. Advance on cell entry.
	if _route.size() > 1 and _route[1] == source:
		_route.pop_front()
	if _route.is_empty() or _route.front() != source or _route.back() != destination:
		_route = _shortest_path.call(source, destination)
	if _route.size() < 2:
		return Vector3.INF
	var next := _route[1]
	# The actor follows the actual floor, including the sloping part of a cell.
	return _maze.to_global(Vector3(next.x * _size, 0.0, next.z * _size))
