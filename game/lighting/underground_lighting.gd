extends Node3D

## A single rig per corridor preview. Layer 2 isolates the actor from the set.
@onready var key: SpotLight3D = $Key
@onready var rim: SpotLight3D = $Rim
@onready var contact: MeshInstance3D = $Contact


func bind_actor(model: Node3D) -> void:
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh.set_layer_mask_value(2, true)


func set_low_power(enabled: bool) -> void:
	key.shadow_enabled = not enabled


## Keep light sources at a steady height through jumps. Only the contact patch
## follows the feet horizontally. Ground height is supplied by the level.
func follow(feet: Vector3, floor_y: float) -> void:
	global_position = Vector3(feet.x, floor_y, feet.z)
	var height := clampf(feet.y - floor_y, 0.0, 1.5)
	contact.scale = Vector3(1.06, 1, 0.72) / (1.0 + height * 0.42)
	contact.visible = not key.shadow_enabled or height < 0.16
