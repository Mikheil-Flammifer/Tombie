extends Resource

## Grid positions use Vector3i(x, height, z). Each horizontal cell is one module.
## Adjacent cells connect only if they are one horizontal step apart and differ
## in height by at most one. Geometry must implement every height transition.
@export var cells: Array[Vector3i] = []
@export var spawn := Vector3i.ZERO
@export var spawn_yaw := 0.0
@export_range(1, 10) var minimum_exits := 2
@export var exits: Dictionary[String, Vector3i] = {}
@export var dead_ends: Array[Vector3i] = []

const CELL_SIZE := 5.0
const LEVEL_HEIGHT := 1.5


func cell_position(cell: Vector3i) -> Vector3:
	return Vector3(cell.x * CELL_SIZE, cell.y * LEVEL_HEIGHT, cell.z * CELL_SIZE)


## A deterministic mirror supplies a second layout variant without altering IDs.
func variant(seed: int) -> Resource:
	var result := duplicate(true)
	if posmod(seed, 2) == 0:
		return result
	for i: int in result.cells.size():
		result.cells[i].x = -result.cells[i].x
	result.spawn.x = -result.spawn.x
	result.spawn_yaw = -result.spawn_yaw
	for id: String in result.exits:
		var cell: Vector3i = result.exits[id]
		cell.x = -cell.x
		result.exits[id] = cell
	for i: int in result.dead_ends.size():
		result.dead_ends[i].x = -result.dead_ends[i].x
	return result


func neighbors(cell: Vector3i) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	if not cells.has(cell):
		return result
	for other in cells:
		var horizontal_distance := absi(other.x - cell.x) + absi(other.z - cell.z)
		if horizontal_distance == 1 and absi(other.y - cell.y) <= 1:
			result.append(other)
	return result


func reachable_from(start: Vector3i) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	if not cells.has(start):
		return result
	result.append(start)
	var index := 0
	while index < result.size():
		for next in neighbors(result[index]):
			if not result.has(next):
				result.append(next)
		index += 1
	return result


## Breadth-first path for a pursuer; callers handle movement and ramp geometry.
func shortest_path(start: Vector3i, destination: Vector3i) -> Array[Vector3i]:
	var path: Array[Vector3i] = []
	if not cells.has(start) or not cells.has(destination):
		return path
	var frontier: Array[Vector3i] = [start]
	var previous: Dictionary[Vector3i, Vector3i] = {start: start}
	var index := 0
	while index < frontier.size() and not previous.has(destination):
		var current := frontier[index]
		for next in neighbors(current):
			if not previous.has(next):
				previous[next] = current
				frontier.append(next)
		index += 1
	if not previous.has(destination):
		return path
	var cursor := destination
	while cursor != start:
		path.push_front(cursor)
		cursor = previous[cursor]
	path.push_front(start)
	return path


## Empty means the layout satisfies the data contract, not that geometry is fair.
func validate() -> Array[String]:
	var errors: Array[String] = []
	var seen: Dictionary[Vector3i, bool] = {}
	var columns: Dictionary[Vector2i, bool] = {}
	for cell in cells:
		if seen.has(cell):
			errors.append("Duplicate cell: %s" % cell)
		seen[cell] = true
		var column := Vector2i(cell.x, cell.z)
		if columns.has(column):
			errors.append("Overlapping vertical cells are not supported: %s" % column)
		columns[column] = true
	if not seen.has(spawn):
		errors.append("Spawn is not a walkable cell")
	var reachable := reachable_from(spawn)
	for cell in seen:
		if not reachable.has(cell):
			errors.append("Unreachable cell: %s" % cell)
	if exits.size() < minimum_exits:
		errors.append("Layout needs at least %d exit IDs" % minimum_exits)
	var exit_cells: Dictionary[Vector3i, bool] = {}
	for id in exits:
		var cell := exits[id]
		if id.strip_edges().is_empty():
			errors.append("Exit ID must not be empty")
		if not seen.has(cell):
			errors.append("Exit %s is not a walkable cell" % id)
		elif not reachable.has(cell):
			errors.append("Exit %s is unreachable" % id)
		if exit_cells.has(cell):
			errors.append("Exit %s shares a cell with another exit" % id)
		exit_cells[cell] = true
	var marked: Dictionary[Vector3i, bool] = {}
	for cell in dead_ends:
		if marked.has(cell):
			errors.append("Duplicate dead end: %s" % cell)
		marked[cell] = true
		if not seen.has(cell):
			errors.append("Dead end is not a walkable cell: %s" % cell)
		elif neighbors(cell).size() != 1:
			errors.append("Dead end must have exactly one connection: %s" % cell)
		if cell == spawn or exit_cells.has(cell):
			errors.append("Dead end cannot be a spawn or exit: %s" % cell)
	for cell in seen:
		if neighbors(cell).size() == 1 and cell != spawn and not exit_cells.has(cell) and not marked.has(cell):
			errors.append("Unmarked dead end: %s" % cell)
		var lower: Array[Vector3i] = []
		for other in neighbors(cell):
			if other.y < cell.y:
				lower.append(other)
		if not lower.is_empty():
			if lower.size() != 1 or neighbors(cell).size() != 2:
				errors.append("Ramp cell needs exactly one lower and one opposite level connection: %s" % cell)
			else:
				var direction := lower[0] - cell
				var upper := Vector3i(cell.x - direction.x, cell.y, cell.z - direction.z)
				if not neighbors(cell).has(upper):
					errors.append("Ramp cell must continue straight at its upper level: %s" % cell)
	return errors
