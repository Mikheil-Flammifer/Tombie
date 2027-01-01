extends Node3D

## Approach from local +Z. The session steps the trap after moving the runner.
enum Phase { IDLE, WARNING, ACTIVE, RECOVERY }

signal phase_changed(next: Phase)
signal hit(body: CharacterBody3D)

@export_range(1.0, 12.0, 0.1, "suffix:m") var warning_distance := 6.0
@export_range(0.05, 2.0, 0.01, "suffix:s") var warning_time := 0.65
@export_range(0.1, 3.0, 0.01, "suffix:s") var active_time := 0.8
@export_range(0.1, 4.0, 0.1, "suffix:s") var recovery_time := 0.7

@onready var hazard: ShapeCast3D = $Hazard
@onready var glow: MeshInstance3D = $Visual.find_child("*Light", true, false)

var phase := Phase.IDLE
var elapsed := 0.0
var _spent := false
var _material := StandardMaterial3D.new()


func _ready() -> void:
	_material.emission_enabled = true
	glow.material_override = _material
	reset()


func reset() -> void:
	_spent = false
	_enter(Phase.IDLE)
	_pose()


func advance(body: CharacterBody3D, delta: float) -> void:
	var local := to_local(body.global_position)
	elapsed += delta
	match phase:
		Phase.IDLE:
			if local.z <= warning_distance and local.z >= 0 and absf(local.x) < 2.5 and absf(local.y) < 2:
				_enter(Phase.WARNING)
		Phase.WARNING:
			if _ready_to_fire(body):
				_enter(Phase.ACTIVE)
			elif _can_disarm() and (local.z < -1.0 or local.z > warning_distance + 0.5):
				reset()
		Phase.ACTIVE:
			if elapsed >= active_time:
				_enter(Phase.RECOVERY)
		Phase.RECOVERY:
			if elapsed >= recovery_time:
				reset()
	_pose()
	if phase == Phase.ACTIVE and not _spent and _touches(hazard, body):
		_spent = true
		hit.emit(body)


func _enter(next: Phase) -> void:
	phase = next
	elapsed = 0.0
	_material.albedo_color = Color("ffd559") if phase == Phase.WARNING else Color("ff4820")
	_material.emission = _material.albedo_color
	_material.emission_energy_multiplier = 2.0 if phase == Phase.ACTIVE else 0.18
	phase_changed.emit(next)


func _ready_to_fire(_body: CharacterBody3D) -> bool:
	return elapsed >= warning_time


func _can_disarm() -> bool:
	return true


func _pose() -> void:
	if phase == Phase.WARNING:
		_material.emission_energy_multiplier = 1.4 + 0.85 * sin(elapsed * TAU * 3.0)


func _touches(cast: ShapeCast3D, body: CharacterBody3D) -> bool:
	cast.force_shapecast_update()
	for i in cast.get_collision_count():
		if cast.get_collider(i) == body:
			return true
	return false
