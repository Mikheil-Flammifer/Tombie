extends CharacterBody3D

const Adventurer = preload("res://game/player/adventurer.gd")
const SPEED := 6.0
const GRAVITY := 22.0
const JUMP_SPEED := 7.25
const START_PITCH := -0.155

@onready var model: Adventurer = $Adventurer
@onready var pivot: Node3D = $Pivot
@onready var arm: SpringArm3D = $Pivot/Arm


func reset_at(spawn: Vector3) -> void:
	position = spawn
	rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	pivot.rotation.x = START_PITCH
	model.rotation.y = 0.0
	model.animate(0.0, 0.0, false)
	reset_physics_interpolation()


func look(motion: Vector2) -> void:
	rotate_y(-motion.x)
	pivot.rotation.x = clampf(pivot.rotation.x - motion.y, -0.79, 0.24)


func move(input: Vector2, jump: bool, delta: float) -> void:
	var direction := basis * Vector3(input.x, 0, input.y)
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	if jump and is_on_floor():
		velocity.y = JUMP_SPEED
	else:
		velocity.y -= GRAVITY * delta
	move_and_slide()
	if input.length_squared() > 0.01:
		var facing := atan2(-input.x, -input.y)
		model.rotation.y = lerp_angle(model.rotation.y, facing, 1.0 - exp(-16.0 * delta))
	var actual := get_real_velocity()
	var speed := Vector2(actual.x, actual.z).length()
	model.animate(delta, clampf(speed / SPEED, 0, 1), not is_on_floor())
	model.visible = arm.get_hit_length() > 0.85
