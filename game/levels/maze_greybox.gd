extends Node3D

const Layout = preload("res://game/levels/maze_layout.gd")
const DEFAULT_LAYOUT = preload("res://game/levels/first_maze_layout.tres")
const WALL_HEIGHT := 5.0
const WALL_THICKNESS := 0.3
const FLOOR_DEPTH := 0.3

signal exit_entered(id: String, body: Node3D)
signal dead_end_entered(cell: Vector3i, body: Node3D)

@export var layout: Layout = DEFAULT_LAYOUT
@export var variant_seed := 0

var active_layout: Layout
var spawn_position := Vector3.ZERO
var spawn_yaw := 0.0


func _ready() -> void:
	build(layout, variant_seed)


## The caller owns session state and decides whether a body can trigger an event.
func build(source: Layout, seed: int = 0) -> void:
	for child in get_children():
		child.free()
	active_layout = source.variant(seed) as Layout
	var errors := active_layout.validate()
	if not errors.is_empty():
		push_error("Invalid maze layout: %s" % [errors])
		return
	spawn_position = active_layout.cell_position(active_layout.spawn)
	spawn_yaw = active_layout.spawn_yaw
	for cell in active_layout.cells:
		_build_cell(cell)
	for id in active_layout.exits:
		var cell: Vector3i = active_layout.exits[id]
		_make_trigger("Exit_" + id, cell, false, id)
		_marker(cell, Color("56dfd0"), 2.5)
		_sign(cell, "EXIT", Color("b5fff1"))
	for cell in active_layout.dead_ends:
		_make_trigger("DeadEnd_%s" % cell, cell, true, "")
		_marker(cell, Color("e56c42"), 0.6)
		var approach: Vector3i = active_layout.neighbors(cell)[0]
		var direction := Vector3(cell.x - approach.x, 0, cell.z - approach.z)
		_sign(approach, "DEAD END", Color("ffb28b"), direction * 1.5)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -25, 0)
	light.light_color = Color("ffd4a0")
	light.light_energy = 0.85
	add_child(light)


func _build_cell(cell: Vector3i) -> void:
	var center := active_layout.cell_position(cell)
	var lower_direction := Vector3i.ZERO
	for neighbor in active_layout.neighbors(cell):
		if neighbor.y < cell.y:
			lower_direction = neighbor - cell
	var floor_center := center + Vector3.DOWN * FLOOR_DEPTH / 2.0
	var floor_size := Vector3(Layout.CELL_SIZE, FLOOR_DEPTH, Layout.CELL_SIZE)
	var floor_rotation := Vector3.ZERO
	if lower_direction != Vector3i.ZERO:
		var angle := atan(Layout.LEVEL_HEIGHT / Layout.CELL_SIZE)
		floor_center.y -= Layout.LEVEL_HEIGHT / 2.0
		floor_rotation = Vector3(angle * lower_direction.z, 0, -angle * lower_direction.x)
		if lower_direction.x != 0:
			floor_size.x = sqrt(Layout.CELL_SIZE ** 2 + Layout.LEVEL_HEIGHT ** 2)
		else:
			floor_size.z = sqrt(Layout.CELL_SIZE ** 2 + Layout.LEVEL_HEIGHT ** 2)
	_box("Floor_%s" % cell, floor_center, floor_size, floor_rotation, Color("746253"))
	var trap_anchor := Marker3D.new()
	trap_anchor.name = "TrapAnchor_%d_%d_%d" % [cell.x, cell.y, cell.z]
	trap_anchor.position = center
	if lower_direction != Vector3i.ZERO:
		trap_anchor.position.y -= Layout.LEVEL_HEIGHT / 2.0
	add_child(trap_anchor)
	for direction: Vector3i in [Vector3i.LEFT, Vector3i.RIGHT, Vector3i.FORWARD, Vector3i.BACK]:
		var connected := false
		for neighbor in active_layout.neighbors(cell):
			if neighbor.x - cell.x == direction.x and neighbor.z - cell.z == direction.z:
				connected = true
		if connected:
			continue
		var offset := Vector3(direction.x, 0, direction.z) * (Layout.CELL_SIZE + WALL_THICKNESS) / 2.0
		var wall_size := Vector3(WALL_THICKNESS, WALL_HEIGHT + Layout.LEVEL_HEIGHT, Layout.CELL_SIZE + WALL_THICKNESS)
		if direction.z != 0:
			wall_size = Vector3(Layout.CELL_SIZE + WALL_THICKNESS, WALL_HEIGHT + Layout.LEVEL_HEIGHT, WALL_THICKNESS)
		_box("Wall_%s_%s" % [cell, direction], center + offset + Vector3.UP * (WALL_HEIGHT - Layout.LEVEL_HEIGHT) / 2.0,
				wall_size, Vector3.ZERO, Color("4b403c"))


func _box(box_name: String, center: Vector3, dimensions: Vector3, angles: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = box_name
	body.position = center
	body.rotation = angles
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var shape := BoxShape3D.new()
	shape.size = dimensions
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = material
	body.add_child(visual)


func _make_trigger(trigger_name: String, cell: Vector3i, dead_end: bool, id: String) -> void:
	var trigger := Area3D.new()
	trigger.name = trigger_name
	trigger.position = active_layout.cell_position(cell) + Vector3.UP
	trigger.collision_layer = 0
	trigger.collision_mask = 2
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.5, 2.5, 3.5)
	collider.shape = shape
	trigger.add_child(collider)
	trigger.body_entered.connect(_on_trigger.bind(cell, dead_end, id))
	add_child(trigger)


func _on_trigger(body: Node3D, cell: Vector3i, dead_end: bool, id: String) -> void:
	if dead_end:
		dead_end_entered.emit(cell, body)
	else:
		exit_entered.emit(id, body)


func _marker(cell: Vector3i, color: Color, height: float) -> void:
	var marker := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.5, 0.5, 0.5)
	marker.mesh = mesh
	marker.position = active_layout.cell_position(cell) + Vector3.UP * height
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	marker.material_override = material
	add_child(marker)


func _sign(cell: Vector3i, text: String, color: Color, offset: Vector3 = Vector3.ZERO) -> void:
	var sign := Label3D.new()
	sign.text = text
	sign.position = active_layout.cell_position(cell) + Vector3.UP * 3.0 + offset
	sign.font_size = 48
	sign.pixel_size = 0.006
	sign.modulate = color
	sign.outline_size = 8
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)
