extends "res://game/traps/timed_trap.gd"

@onready var teeth: Node3D = $Visual/Teeth


func _pose() -> void:
	super()
	var lift := 0.0
	if phase == Phase.ACTIVE:
		lift = clampf(elapsed / 0.09, 0.0, 1.0)
	elif phase == Phase.RECOVERY:
		lift = 1.0 - clampf(elapsed / 0.14, 0.0, 1.0)
	teeth.position.y = lerpf(-0.7, 0.0, lift)
	hazard.position.y = teeth.position.y + 0.35
