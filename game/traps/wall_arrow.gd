extends "res://game/traps/timed_trap.gd"

signal pressed

@onready var button: ShapeCast3D = $Button
@onready var plate: Node3D = $Visual/Plate
@onready var bolt: Node3D = $Visual/Bolt

var depressed := false


func reset() -> void:
	depressed = false
	super()


func _ready_to_fire(body: CharacterBody3D) -> bool:
	if not depressed and _touches(button, body):
		depressed = true
		elapsed = 0.0
		pressed.emit()
	return depressed and elapsed >= warning_time


func _can_disarm() -> bool:
	return not depressed


func _pose() -> void:
	super()
	plate.position.y = -0.092 if depressed and phase != Phase.RECOVERY else 0.0
	bolt.visible = phase == Phase.ACTIVE
	if bolt.visible:
		bolt.position.x = lerpf(-2.10, 3.35, elapsed / active_time)
		hazard.position = bolt.position - Vector3.RIGHT * 0.60
	else:
		bolt.position.x = -2.10
