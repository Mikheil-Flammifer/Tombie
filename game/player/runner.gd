extends CharacterBody3D

const Adventurer = preload("res://game/player/adventurer.gd")
const SPEED := 6.0
const ACCELERATION := 40.0
const BRAKING := 55.0
const AIR_ACCELERATION := 12.0
const TURN_SPEED := 3.1
const STEER_RESPONSE := 12.0
const GRAVITY := 22.0
const JUMP_SPEED := 7.25
const COYOTE_TIME := 0.10
const JUMP_BUFFER := 0.12
const START_PITCH := -0.155

@onready var model: Adventurer = $Adventurer
# Only the original tomb scene includes the built-in view.
@onready var pivot: Node3D = get_node_or_null("Pivot")
@onready var arm: SpringArm3D = get_node_or_null("Pivot/Arm")

var _steering := 0.0
var _grace_left := 0.0
var _jump_left := 0.0
var _stumble_left := 0.0
var _stumble_duration := 0.0


func reset_at(spawn: Vector3, yaw: float = 0.0) -> void:
	position = spawn
	rotation = Vector3(0, yaw, 0)
	velocity = Vector3.ZERO
	_steering = 0.0
	_grace_left = 0.0
	_jump_left = 0.0
	_stumble_left = 0.0
	if pivot:
		pivot.rotation.x = START_PITCH
	model.rotation.y = 0.0
	model.rotation.x = 0.0
	model.visible = true
	model.reset_pose()
	reset_physics_interpolation()


## External hits can interrupt a stride. Steering and gravity stay active.
func stumble(seconds: float) -> void:
	if _stumble_left > 0.0 or seconds <= 0.0:
		return
	_stumble_duration = seconds
	_stumble_left = seconds


func look(motion: Vector2) -> void:
	if not pivot:
		return
	rotate_y(-motion.x)
	pivot.rotation.x = clampf(pivot.rotation.x - motion.y, -0.79, 0.24)


## The tomb uses continuous forward motion. Steering changes heading, never throttle.
func run_forward(steer: float, jump: bool, delta: float) -> void:
	_steering = move_toward(_steering, clampf(steer, -1, 1), STEER_RESPONSE * delta)
	rotate_y(-_steering * TURN_SPEED * delta)
	move(Vector2.UP, jump, delta)


## Call once per physics tick. A separate camera rig can supply its world yaw.
func move(input: Vector2, jump: bool, delta: float, camera_yaw: float = global_rotation.y) -> void:
	var desired := input.limit_length().rotated(-camera_yaw) * SPEED
	if _stumble_left > 0.0:
		desired *= 0.22
		_stumble_left = maxf(0.0, _stumble_left - delta)
		model.rotation.x = -0.43 * sin(PI * _stumble_left / _stumble_duration)
	var horizontal := Vector2(velocity.x, velocity.z)
	var rate := BRAKING if desired.is_zero_approx() else ACCELERATION
	if not is_on_floor():
		rate = AIR_ACCELERATION
	horizontal = horizontal.move_toward(desired, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	_update_jump(jump, delta)
	var impact_speed := maxf(-velocity.y, 0.0) if not is_on_floor() else 0.0
	move_and_slide()

	var actual := get_real_velocity()
	var speed := Vector2(actual.x, actual.z).length()
	if speed > 0.1:
		var facing := atan2(-actual.x, -actual.z) - global_rotation.y
		model.rotation.y = lerp_angle(model.rotation.y, facing, 1.0 - exp(-16.0 * delta))
	model.animate(delta, clampf(speed / SPEED, 0, 1), velocity.y, is_on_floor(), impact_speed)
	if arm:
		model.visible = arm.get_hit_length() > 0.85


func _update_jump(pressed: bool, delta: float) -> void:
	if is_on_floor():
		_grace_left = COYOTE_TIME
	else:
		_grace_left = maxf(0.0, _grace_left - delta)
	_jump_left = JUMP_BUFFER if pressed else maxf(0.0, _jump_left - delta)
	# Consume both windows together so the jump itself cannot grant a second one.
	if _jump_left > 0 and _grace_left > 0:
		velocity.y = JUMP_SPEED
		_grace_left = 0.0
		_jump_left = 0.0
	else:
		velocity.y -= GRAVITY * delta
