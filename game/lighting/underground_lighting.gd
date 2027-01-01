extends Node3D

## Use one rig per viewport. Layer 2 isolates the actor from the set.
@onready var key: SpotLight3D = $Key
@onready var rim: SpotLight3D = $Rim
@onready var contact: MeshInstance3D = $Contact


func bind_actor(model: Node3D) -> void:
	var viewport := get_viewport()
	viewport.positional_shadow_atlas_size = 512
	viewport.positional_shadow_atlas_quad_0 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh.set_layer_mask_value(2, true)
	set_low_power(false)


func set_low_power(enabled: bool) -> void:
	key.shadow_enabled = not enabled
	get_viewport().scaling_3d_scale = 0.8 if enabled else 1.0
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if enabled else Viewport.MSAA_2X


## Keep light sources at a steady height through jumps. Only the contact patch
## follows the feet horizontally. Ground height is supplied by the level.
func follow(feet: Vector3, floor_y: float) -> void:
	global_position = Vector3(feet.x, floor_y, feet.z)
	var height := clampf(feet.y - floor_y, 0.0, 1.5)
	contact.scale = Vector3(1.06, 1, 0.72) / (1.0 + height * 0.42)
	contact.visible = not key.shadow_enabled or height < 0.16
