extends Node3D

const BAY = preload("res://game/lighting/torch_bay.tscn")
const CROSSING = preload("res://game/lighting/crypt_crossing.tscn")
const TORCH_WALL = preload("res://game/lighting/torch_wall.tscn")
const EXIT = preload("res://game/lighting/sanctuary_wall.tscn")
const WARDEN = preload("res://game/levels/crypt_warden.tscn")
const RIBS = preload("res://game/props/buried_ribs.tscn")
const CELL := 5.4
const MAP: Array[String] = [
	"#############",
	"#.....G.....#",
	"#.###.#.###.#",
	"#...#...#...#",
	"###.#####.###",
	"#.*...#...*.#",
	"#.###.#.###.#",
	"#.....*.....#",
	"#.###...###.#",
	"#...##.##...#",
	"###.##P##.###",
	"#...........#",
	"#############",
]
const MODULE_SIZE := 5.0
const WALL_INSET := 0.49
const DIRECTIONS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

var spawn: Vector3
var gate: Vector3
var relics: Array[Vector3] = []
var _walls := StaticBody3D.new()


func cell_position(x: int, y: int) -> Vector3:
	return Vector3(x - 6, 0, y - 10) * CELL


func _ready() -> void:
	_walls.name = "Collision"
	_walls.collision_mask = 0
	add_child(_walls)
	var span := CELL * MAP.size()
	_solid(cell_position(6, 6) + Vector3.DOWN * 0.2, Vector3(span, 0.4, span))
	# Limit the spring arm under the vault, above the runner's jump apex.
	_solid(cell_position(6, 6) + Vector3.UP * 3.75, Vector3(span, 0.3, span))
	var occluder := BoxOccluder3D.new()
	# Overlap the hidden cores slightly to avoid seeing distant rooms through
	# the seam between adjacent occluders, including above the barrel vault.
	occluder.size = Vector3(CELL + 0.04, 12, CELL + 0.04)
	get_viewport().use_occlusion_culling = true
	for y in MAP.size():
		for x in MAP[y].length():
			var center := cell_position(x, y)
			match MAP[y][x]:
				"#":
					var block := center + Vector3.UP * 2.5
					_solid(block, Vector3(CELL + 2 * WALL_INSET, 5, CELL + 2 * WALL_INSET))
					var cover := OccluderInstance3D.new()
					cover.occluder = occluder
					cover.position = block
					add_child(cover)
					continue
				"P": spawn = center
				"G": gate = center + Vector3.FORWARD * 1.72
				"*": relics.append(center)
			_build_cell(Vector2i(x, y), center)

	# Place statues against the unlit sides of the straight bays.
	_place(WARDEN, cell_position(6, 9) + Vector3.LEFT * 1.82, deg_to_rad(219))
	_place(WARDEN, cell_position(3, 4) + Vector3.LEFT * 1.82, deg_to_rad(219))
	_place(WARDEN, cell_position(9, 4) + Vector3.LEFT * 1.82, deg_to_rad(-39))
	_place(RIBS, spawn + Vector3(1.48, 0, -3.75), deg_to_rad(149))
	_place(RIBS, cell_position(1, 7) + Vector3(-1.52, 0, 0.8), 0.6)
	_place(RIBS, cell_position(11, 6) + Vector3(1.54, 0, -0.7), -1.3)


func _build_cell(cell: Vector2i, center: Vector3) -> void:
	var closed: Array[Vector2i] = []
	for direction in DIRECTIONS:
		var neighbor := cell + direction
		if MAP[neighbor.y][neighbor.x] == "#":
			closed.append(direction)

	# A complete bay has two solid sides. Build other tiles from open arches
	# and add walls only on closed edges so that every turn stays traversable.
	var is_exit := MAP[cell.y][cell.x] == "G"
	if not is_exit and closed.size() == 2 and closed[0] == -closed[1]:
		var yaw := PI * 0.5 if closed[0].y != 0 else 0.0
		if (cell.x + cell.y) % 2 != 0:
			yaw += PI
		_module(BAY, center, yaw)
		return
	_module(CROSSING, center, 0.0)
	# The crossing has a pier in each corner, including inside open rooms.
	for x: int in [-1, 1]:
		for z: int in [-1, 1]:
			var offset := Vector3(x, 0, z) * (2.16 * CELL / MODULE_SIZE)
			_solid(center + offset + Vector3.UP * 1.8, Vector3(0.72, 3.6, 0.72))
	for direction in closed:
		if is_exit and direction == Vector2i.UP:
			_module(EXIT, center + Vector3.FORWARD * CELL * 0.5, PI)
		else:
			# The torch wall sits on its module's local -X edge.
			_module(TORCH_WALL, center, atan2(direction.y, -direction.x))


func _module(scene: PackedScene, center: Vector3, yaw: float) -> void:
	var tile := _place(scene, center, yaw)
	tile.scale = Vector3(CELL / MODULE_SIZE, 1.0, CELL / MODULE_SIZE)


func _place(scene: PackedScene, center: Vector3, yaw: float) -> Node3D:
	var item := scene.instantiate() as Node3D
	item.position = center
	item.rotation.y = yaw
	add_child(item)
	return item


func _solid(pos: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = pos
	_walls.add_child(collider)
