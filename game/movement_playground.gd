extends Node3D

const Runner = preload("res://game/player/runner.gd")
const CameraRig = preload("res://game/camera/camera_rig.gd")
const SPAWN_YAW := -PI / 2.0 # The first corridor runs along +X.

@onready var spawn: Marker3D = $MovementTest/Spawn
@onready var runner: Runner = $Runner
@onready var rig: CameraRig = $CameraRig
@onready var controls: Label = $Controls

var running := false
var _wait_for_release := false
var _previous_mouse_mode: Input.MouseMode


func _ready() -> void:
	_previous_mouse_mode = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	rig.camera.make_current()
	restart()


func _exit_tree() -> void:
	Input.mouse_mode = _previous_mouse_mode


func restart() -> void:
	running = false
	controls.show()
	_wait_for_release = _start_held() or not _look_input().is_zero_approx()
	runner.reset_at(to_local(spawn.global_position), SPAWN_YAW)
	rig.reset_view(runner.global_rotation.y)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart"):
		restart()
	elif event.is_action_pressed(&"ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rig.apply_mouse_look(event.screen_relative)


func _start_held() -> bool:
	return (Input.is_action_pressed(&"move_forward") or Input.is_action_pressed(&"jump")
			or Input.is_action_pressed(&"move_left") or Input.is_action_pressed(&"move_right"))


func _look_input() -> Vector2:
	return Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down")


func _physics_process(delta: float) -> void:
	var look := _look_input()
	if _wait_for_release:
		_wait_for_release = _start_held() or not look.is_zero_approx()
		runner.move(Vector2.ZERO, false, delta)
		return
	var jump := Input.is_action_just_pressed(&"jump")
	if not running and (_start_held() or jump):
		running = true
		controls.hide()

	# Both steering and look turn the rig. Only its smoothed heading drives the body.
	look.x += Input.get_axis(&"move_left", &"move_right")
	rig.apply_stick_look(look, delta)
	var yaw := rig.get_horizontal_yaw()
	runner.global_rotation.y = yaw
	runner.move(Vector2.UP if running else Vector2.ZERO, jump, delta, yaw)
	var focus := runner.global_position + Vector3.UP * rig.target_height
	runner.model.visible = rig.camera.global_position.distance_to(focus) > 0.85
