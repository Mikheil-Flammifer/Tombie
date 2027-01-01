extends MeshInstance3D

const Forms = preload("res://game/art/forms.gd")


func _ready() -> void:
	mesh = Forms.gem()
	var gold := Forms.material(Color("ecaf4b"), 0.75)
	gold.roughness = 0.32
	material_override = gold
	Forms.halo(self, Vector3.ZERO, Color("f7bd5e70"), 2.2)
	var light := OmniLight3D.new()
	light.position = Vector3(0.62, 0.72, 0.5)
	light.light_color = Color("f9c787")
	light.omni_range = 3.3
	light.light_energy = 1.1
	light.distance_fade_enabled = true
	light.distance_fade_begin = 10.0
	light.distance_fade_length = 5.0
	add_child(light)


func _process(delta: float) -> void:
	rotation.y += delta * 1.6
	position.y = 0.22 + 0.15 * sin(rotation.y * 1.6)
