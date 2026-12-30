extends Node3D

## Short, straight training course for measuring jumps and chase distance at 6 m/s.
const FLOOR = preload("res://game/art/tomb_kit/floor.glb")
const WALL = preload("res://game/art/tomb_kit/wall.glb")
const CELL := 5.0
const GAP := 2.0
const FINISH := 50.0

@onready var pits: Array[Node] = $Pits.get_children()


func _ready() -> void:
	for i in range(-1, 12):
		var center := Vector3(i * CELL, 0, 0)
		# Shorten the two slabs beside the pit. Neither collision nor art spans the gap.
		var offset := 0.0
		for pit: Area3D in pits:
			if absf(center.x - pit.position.x) <= CELL / 2:
				offset = signf(center.x - pit.position.x) * GAP / 4
		var width := CELL - 2.0 * absf(offset)
		var floor_at := center + Vector3.RIGHT * offset
		_tile(FLOOR, floor_at, PI / 2, width / CELL)
		_box(floor_at + Vector3.DOWN * 0.15, Vector3(width, 0.3, CELL))
		for side: int in [-1, 1]:
			_tile(WALL, center + Vector3.BACK * side * 2.5, PI if side == -1 else 0.0)
			_box(center + Vector3(0, 2.5, side * 2.65), Vector3(5, 5, 0.3))
	for x: float in [-7.5, 57.5]:
		_tile(WALL, Vector3.RIGHT * x, PI / 2 if x > 0 else -PI / 2)
		_box(Vector3(x, 2.5, 0), Vector3(0.3, 5, 5))
	_box(Vector3(25, 5.12, 0), Vector3(65, 0.24, 5), Color("302733"))
	for i in 9:
		var light := OmniLight3D.new()
		light.position = Vector3(i * 7, 3.2, 0.9 if i % 2 == 0 else -0.9)
		light.light_color = Color("ffb469") if i < 7 else Color("61ffdf")
		light.light_energy = 3.4
		light.omni_range = 8.5
		add_child(light)
	_box(Vector3(FINISH, 0.025, 0), Vector3(0.28, 0.04, CELL), Color("47f5d1"))


func _tile(scene: PackedScene, at: Vector3, yaw: float, depth: float = 1.0) -> void:
	var model := scene.instantiate() as Node3D
	model.position = at
	model.rotation.y = yaw
	model.scale.z = depth
	add_child(model)


func _box(at: Vector3, size: Vector3, color: Color = Color.TRANSPARENT) -> void:
	var body := StaticBody3D.new()
	body.position = at
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	if color.a > 0:
		var visual := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = size
		visual.mesh = box
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		visual.material_override = material
		body.add_child(visual)
	add_child(body)
