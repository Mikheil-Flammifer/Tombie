extends CharacterBody3D

## Reports a catch once per chase. The session owns all outcomes.
signal caught(target: Node3D)

@export_range(0.0, 15.0, 0.1, "suffix:m/s") var chase_speed := 5.2
@export_range(0.1, 4.0, 0.05, "suffix:m") var catch_distance := 1.05

const GRAVITY := 22.0
const STRIDE_SPEED := 5.2
const TORSO := Vector3.UP * 0.95
@onready var animation: AnimationPlayer = $Visual/AnimationPlayer

var _target: Node3D
var _waypoint: Callable
var _waiting_for_world := false


func _ready() -> void:
	stop_chase()


## Call after adding to the tree. Spawn is a world transform with feet on the floor.
func start_chase(target: Node3D, next_waypoint: Callable, spawn: Transform3D) -> void:
	stop_chase()
	global_transform = spawn
	reset_physics_interpolation()
	_target = target
	_waypoint = next_waypoint
	_waiting_for_world = true
	animation.speed_scale = 0.0
	animation.play(&"Chase")
	animation.advance(0.0)
	set_physics_process(true)


func stop_chase() -> void:
	set_physics_process(false)
	_target = null
	_waypoint = Callable()
	velocity = Vector3.ZERO
	animation.stop(true)


## The session knows where a break in the floor starts.
func jump_gap() -> void:
	if is_physics_processing() and is_on_floor():
		velocity.y = 7.6


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_target) or not _waypoint.is_valid():
		stop_chase()
		return
	# A session may rebuild or move the maze and start pursuit in the same tick.
	# Wait for the new walls to reach the physics server before querying sight.
	if _waiting_for_world:
		_waiting_for_world = false
		return
	var goal := _target.global_position
	var next: Vector3 = _waypoint.call(global_position, goal)
	var step := Vector3.ZERO
	if next.is_finite():
		step = next - global_position
		step.y = 0.0
		step = step.limit_length(chase_speed * delta)
		if not step.is_zero_approx():
			var heading := atan2(-step.x, -step.z)
			global_rotation.y = lerp_angle(global_rotation.y, heading, 1.0 - exp(-16.0 * delta))
	velocity.x = step.x / delta
	velocity.z = step.z / delta
	velocity.y -= GRAVITY * delta
	move_and_slide()
	animation.speed_scale = get_real_velocity().length() / STRIDE_SPEED

	if next.is_finite() and global_position.distance_to(goal) <= catch_distance:
		var sight := PhysicsRayQueryParameters3D.create(global_position + TORSO, goal + TORSO, collision_mask)
		if get_world_3d().direct_space_state.intersect_ray(sight).is_empty():
			var victim := _target
			stop_chase()
			animation.speed_scale = 1.0
			animation.play(&"Catch", 0.09)
			caught.emit(victim)
