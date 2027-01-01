extends Control

const Maze = preload("res://game/levels/maze_greybox.gd")
const Layout = preload("res://game/levels/maze_layout.gd")

@export var maze: Maze
@export var target: Node3D
@export_range(1, 5) var radius_cells := 2
@export var pixels_per_cell := 22.0


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


## Exposed for validation and other HUDs; no exit IDs or destination data leave here.
func visible_cells() -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	if not is_instance_valid(maze) or not is_instance_valid(target) or maze.active_layout == null:
		return result
	var player := maze.to_local(target.global_position)
	for cell in maze.active_layout.cells:
		var center := maze.active_layout.cell_position(cell)
		var horizontal := Vector2(center.x - player.x, center.z - player.z)
		if horizontal.length() <= float(radius_cells) * Layout.CELL_SIZE:
			result.append(cell)
	return result


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("18151bf0"))
	draw_rect(Rect2(Vector2.ZERO, size), Color("d5a76a"), false, 2.0)
	if not is_instance_valid(maze) or not is_instance_valid(target) or maze.active_layout == null:
		return
	var player := maze.to_local(target.global_position)
	var center := size / 2.0
	for cell in visible_cells():
		var world := maze.active_layout.cell_position(cell)
		var offset := Vector2(world.x - player.x, world.z - player.z) * pixels_per_cell / Layout.CELL_SIZE
		var height_difference := world.y - player.y
		var tint := Color("b69c80") if absf(height_difference) < Layout.LEVEL_HEIGHT * 0.6 else Color("786b62")
		draw_rect(Rect2(center + offset - Vector2.ONE * pixels_per_cell / 2.0,
				Vector2.ONE * (pixels_per_cell - 1.0)), tint)
		if height_difference > Layout.LEVEL_HEIGHT * 0.6:
			draw_string(ThemeDB.fallback_font, center + offset + Vector2(-4, 5), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
		elif height_difference < -Layout.LEVEL_HEIGHT * 0.6:
			draw_string(ThemeDB.fallback_font, center + offset + Vector2(-4, 5), "-", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	var forward := Vector2.UP.rotated(-target.global_rotation.y + maze.global_rotation.y)
	var side := forward.rotated(PI / 2.0)
	draw_colored_polygon(PackedVector2Array([center + forward * 8, center - forward * 5 + side * 5,
			center - forward * 5 - side * 5]), Color("fff2d4"))
