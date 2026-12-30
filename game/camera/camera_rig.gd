extends Node3D

## Reusable camera: the parent supplies the follow target and forwards look input.
@export var target: Node3D
@export_range(0.0001, 0.02, 0.0001) var mouse_sensitivity := 0.0026
@export_range(0.1, 8.0, 0.1) var stick_sensitivity := 2.4
@export_range(1.0, 30.0, 0.5) var follow_smoothing := 12.0
@export_range(1.0, 30.0, 0.5) var rotation_smoothing := 14.0
@export_range(0.1, 20.0, 0.1) var recovery_speed := 5.0
@export var target_height := 1.6
@export var minimum_pitch := -0.79
@export var maximum_pitch := 0.24

const START_PITCH := -0.155

@onready var pivot: Node3D = $Pivot
@onready var arm: SpringArm3D = $Pivot/SpringArm3D
@onready var camera: Camera3D = $Pivot/SpringArm3D/Camera3D

var _yaw := 0.0
var _pitch := START_PITCH
var _maximum_distance := 3.65
var _ready_to_recover := false


func _ready() -> void:
	_maximum_distance = arm.spring_length
	if is_instance_valid(target):
		reset_view()


## Call after assigning the target and after teleporting or restarting it.
func reset_view(yaw: float = 0.0) -> void:
	_yaw = yaw
	_pitch = clampf(START_PITCH, minimum_pitch, maximum_pitch)
	global_rotation = Vector3(0, _yaw, 0)
	pivot.rotation.x = _pitch
	if is_instance_valid(target):
		global_position = target.global_position + Vector3.UP * target_height
	arm.spring_length = _maximum_distance
	_ready_to_recover = false
	reset_physics_interpolation()


## Mouse deltas are pixels. The caller handles capture and forwards each event once.
func apply_mouse_look(delta_pixels: Vector2) -> void:
	_apply_look(delta_pixels * mouse_sensitivity)


## Stick is normalized and delta is seconds; no action names are required here.
func apply_stick_look(stick: Vector2, delta: float) -> void:
	_apply_look(stick.limit_length() * stick_sensitivity * delta)


## World yaw for the integration layer to supply to camera-relative movement.
func get_horizontal_yaw() -> float:
	return global_rotation.y


func _apply_look(delta: Vector2) -> void:
	_yaw -= delta.x
	_pitch = clampf(_pitch - delta.y, minimum_pitch, maximum_pitch)


func _physics_process(delta: float) -> void:
	if is_instance_valid(target):
		var desired := target.global_position + Vector3.UP * target_height
		global_position = global_position.lerp(desired, 1.0 - exp(-follow_smoothing * delta))
	global_rotation.y = lerp_angle(global_rotation.y, _yaw, 1.0 - exp(-rotation_smoothing * delta))
	pivot.rotation.x = lerpf(pivot.rotation.x, _pitch, 1.0 - exp(-rotation_smoothing * delta))
	# The spring arm contracts immediately on collision. Grow its requested
	# length gradually after clearance, without smoothing through a wall.
	if _ready_to_recover:
		var safe_length := minf(arm.spring_length, arm.get_hit_length())
		arm.spring_length = minf(_maximum_distance, safe_length + recovery_speed * delta)
	else:
		_ready_to_recover = true
