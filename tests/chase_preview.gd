extends Node3D

## Standalone F6 replay and test fixture. A single bent lane with a raised end.
const Runner = preload("res://game/player/runner.gd")
const Pursuer = preload("res://game/enemies/skeleton_pursuer.gd")
const ChaseGrid = preload("res://game/enemies/chase_grid.gd")
const FLOOR = preload("res://game/art/tomb_kit/floor.glb")
const WALL = preload("res://game/art/tomb_kit/wall.glb")
const CORNER = preload("res://game/art/tomb_kit/corner.glb")
const RAMP = preload("res://game/art/tomb_kit/ramp.glb")
const CELLS: Array[Vector3i] = [
	Vector3i(-2, 0, 0), Vector3i(-1, 0, 0), Vector3i.ZERO,
	Vector3i(0, 0, -1), Vector3i(0, 1, -2), Vector3i(0, 1, -3),
]

@onready var runner: Runner = $Runner
@onready var pursuer: Pursuer = $Pursuer
@onready var grid := ChaseGrid.new(self, CELLS, 5.0, _path)
@onready var camera: Camera3D = $Camera

var finished := false
var _turning := false


func _ready() -> void:
	_build_lane()
	pursuer.caught.connect(_on_caught)
	restart()


func restart() -> void:
	finished = false
	_turning = false
	runner.reset_at(Vector3(-6.5, 0, 0), -PI / 2)
	var start := Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(-10, 0, 0))
	pursuer.start_chase(runner, grid.next_waypoint, global_transform * start)
	$Hint.text = "Chase test     /     R to replay"
	_frame_actors()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart"):
		restart()


func _physics_process(delta: float) -> void:
	if finished:
		return
	# Turn into the rising corridor and let the end wall hold up the runner.
	if runner.position.x >= -1.96:
		_turning = true
	var steer := -1.0 if _turning and runner.rotation.y < -0.025 else 0.0
	runner.run_forward(steer, false, delta)
	_frame_actors()


func _on_caught(_target: Node3D) -> void:
	finished = true
	$Hint.text = "Caught     /     R to replay"


func _frame_actors() -> void:
	var focus := (runner.position + pursuer.position) * 0.5 + Vector3.UP
	var side := -1.8 * clampf(1.0 + focus.z / 6.0, 0.0, 1.0)
	camera.position = focus + Vector3(side, 4.0, 6.4)
	camera.look_at(to_global(focus))


func _path(start: Vector3i, end: Vector3i) -> Array[Vector3i]:
	var a := CELLS.find(start)
	var b := CELLS.find(end)
	var cells := CELLS.slice(mini(a, b), maxi(a, b) + 1)
	if a > b:
		cells.reverse()
	return cells


func _build_lane() -> void:
	for cell in CELLS:
		var base := Vector3(cell.x * 5, cell.y * 1.5, cell.z * 5)
		if cell.z == -2:
			var slope := atan(1.5 / 5.0)
			_place(RAMP, base + Vector3.DOWN * 1.5)
			var surface := base + Vector3.DOWN * 0.75
			_box(surface + Vector3.DOWN.rotated(Vector3.RIGHT, slope) * 0.15,
					Vector3(5, 0.3, Vector2(5, 1.5).length()), slope)
		else:
			_place(FLOOR, base, PI / 2 if cell.x < 0 else 0.0)
			_box(base + Vector3.DOWN * 0.15, Vector3(5, 0.3, 5))
		if cell.x < 0:
			_place(WALL, base + Vector3.FORWARD * 2.5, PI)
			_box(base + Vector3(0, 2.5, -2.65), Vector3(5, 5, 0.3))
		else:
			if cell.z < 0:
				_place(WALL, base + Vector3.LEFT * 2.5, -PI / 2)
				_box(base + Vector3(-2.65, 1.75, 0), Vector3(0.3, 6.5, 5))
			if cell.z == -3:
				_place(CORNER, base, PI / 2)
				_box(base + Vector3(0, 2.5, -2.65), Vector3(5, 5, 0.3))
			else:
				_place(WALL, base + Vector3.RIGHT * 2.5, PI / 2)
			_box(base + Vector3(2.65, 1.75, 0), Vector3(0.3, 6.5, 5))


func _place(scene: PackedScene, at: Vector3, yaw: float = 0.0) -> void:
	var module := scene.instantiate() as Node3D
	module.position = at
	module.rotation.y = yaw
	add_child(module)


func _box(at: Vector3, size: Vector3, slope: float = 0.0) -> void:
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.position = at
	body.rotation.x = slope
	body.add_child(collider)
	add_child(body)
