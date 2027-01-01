extends SceneTree

const Layout = preload("res://game/levels/maze_layout.gd")
const SAMPLE = preload("res://game/levels/first_maze_layout.tres")
const EAST = preload("res://game/levels/second_maze_east.tres")
const UPPER = preload("res://game/levels/second_maze_upper.tres")

var _failed := false


func _initialize() -> void:
	var layout := SAMPLE.duplicate(true) as Layout
	_check(layout.validate().is_empty(), "Sample first maze must validate: %s" % [layout.validate()])
	_check(layout.reachable_from(layout.spawn).size() == layout.cells.size(), "All sample cells are reachable")
	_check(layout.neighbors(Vector3i(2, 0, -1)).has(Vector3i(2, 1, -2)), "A one-level ramp connects")
	_check(not layout.neighbors(Vector3i(0, 0, 0)).has(Vector3i(2, 0, 0)), "Non-adjacent cells do not connect")
	_check(layout.exits.size() == 2 and layout.dead_ends.size() == 1, "Sample has two exits and a dead end")
	var path := layout.shortest_path(layout.spawn, layout.exits["upper"])
	_check(path.size() == 6 and path[0] == layout.spawn and path[-1] == layout.exits["upper"], "Path connects spawn to upper exit")
	_check(layout.shortest_path(layout.spawn, Vector3i(999, 0, 0)).is_empty(), "Missing destinations have no path")
	var broken := layout.duplicate(true) as Layout
	broken.cells.append(Vector3i(99, 0, 99))
	_check(not broken.validate().is_empty(), "Disconnected cells must fail validation")
	broken = layout.duplicate(true) as Layout
	broken.dead_ends.clear()
	_check(not broken.validate().is_empty(), "An unmarked dead end must fail validation")
	broken = layout.duplicate(true) as Layout
	broken.exits["upper"] = broken.exits["east"]
	_check(not broken.validate().is_empty(), "Exits must occupy distinct cells")
	broken = layout.duplicate(true) as Layout
	broken.cells.append(broken.spawn)
	_check(not broken.validate().is_empty(), "Duplicate cells must fail validation")
	for source: Layout in [SAMPLE, EAST, UPPER]:
		for seed in 4:
			var variant := source.variant(seed) as Layout
			_check(variant.validate().is_empty(), "Each stage and mirrored variant must validate")
			_check(variant.exits.keys() == source.exits.keys(), "Variation preserves exit IDs")
			for i in source.cells.size():
				var expected := source.cells[i]
				if seed % 2 == 1:
					expected.x = -expected.x
				_check(variant.cells[i] == expected, "Seed consistently mirrors cells")
	if not _failed:
		print("Maze layout checks passed")
	quit(1 if _failed else 0)


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failed = true
