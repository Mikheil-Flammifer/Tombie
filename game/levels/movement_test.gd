extends Node3D

## A simple collision playground. Coordinates are in metres; the floor is at y=0.
## The scene deliberately does not own a runner or camera.
const CELL_SIZE := 5.0
const WALL_HEIGHT := 5.0
const FLOOR_DEPTH := 0.4
const WALL_THICKNESS := 0.3

# P = spawn, . = walkable space, # = solid. Each cell is 5 × 5 metres.
# The room on the right is open; the left side has a bend and T-junction.
const LAYOUT: Array[String] = [
	"#############",
	"#P..#.......#",
	"###.#.......#",
	"#...#.......#",
	"#.#.........#",
	"#.#.#.......#",
	"#...#.......#",
	"#############",
]

@onready var environment: Node3D = $Environment
@onready var spawn: Marker3D = $Spawn


func _ready() -> void:
	_build_playground()


func _build_playground() -> void:
	var world := Node3D.new()
	world.name = "WorldCollision"
	environment.add_child(world)
	for row in LAYOUT.size():
		for column in LAYOUT[row].length():
			var tile := LAYOUT[row][column]
			var center := _cell_position(column, row)
			if tile == "#":
				continue
			_box(world, "Floor_%d_%d" % [column, row],
					center + Vector3.DOWN * FLOOR_DEPTH / 2.0,
					Vector3(CELL_SIZE, FLOOR_DEPTH, CELL_SIZE), Color("716457"))
			if tile == "P":
				spawn.position = center
			for direction: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next := Vector2i(column, row) + direction
				if _is_walkable(next):
					continue
				var offset := Vector3(direction.x, 0, direction.y) * (CELL_SIZE + WALL_THICKNESS) / 2.0
				var size := Vector3(WALL_THICKNESS, WALL_HEIGHT, CELL_SIZE + WALL_THICKNESS)
				if direction.y != 0:
					size = Vector3(CELL_SIZE + WALL_THICKNESS, WALL_HEIGHT, WALL_THICKNESS)
				_box(world, "Wall_%d_%d_%d_%d" % [column, row, direction.x, direction.y],
						center + offset + Vector3.UP * WALL_HEIGHT / 2.0, size, Color("49413c"))

	# Two low blocks in the open area: both fit under the agreed 1.2 m jump.
	_box(world, "JumpBlockLow", _cell_position(7, 2) + Vector3.UP * 0.3,
			Vector3(2.0, 0.6, 0.5), Color("bd8954"))
	_box(world, "JumpBlockHigh", _cell_position(9, 2) + Vector3.UP * 0.4,
			Vector3(2.0, 0.8, 0.5), Color("bd8954"))
	# A 2 m gap between the blocks exercises camera and player clearance.
	var narrow_center := _cell_position(9, 5)
	for side: int in [-1, 1]:
		_box(world, "Narrow_%d" % side, narrow_center + Vector3(side * 1.75, 2.5, 0),
				Vector3(1.5, WALL_HEIGHT, 4.0), Color("675b50"))


func _is_walkable(cell: Vector2i) -> bool:
	return cell.y >= 0 and cell.y < LAYOUT.size() and cell.x >= 0 \
			and cell.x < LAYOUT[cell.y].length() and LAYOUT[cell.y][cell.x] != "#"


func _cell_position(column: int, row: int) -> Vector3:
	return Vector3(column * CELL_SIZE, 0, row * CELL_SIZE)


func _box(parent: Node3D, box_name: String, center: Vector3, size: Vector3, color: Color) -> void:
	var holder := StaticBody3D.new()
	holder.name = box_name
	holder.position = center
	holder.collision_layer = 1
	holder.collision_mask = 0
	parent.add_child(holder)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	holder.add_child(collision)
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	visual.material_override = material
	holder.add_child(visual)
