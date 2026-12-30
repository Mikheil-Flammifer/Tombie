extends MeshInstance3D

const Forms = preload("res://game/art/forms.gd")


func _ready() -> void:
	mesh = Forms.gem()
	material_override = Forms.material(Color("ff9a18"), 1.25)
	scale = Vector3.ONE * 1.32
	Forms.halo(self, Vector3.ZERO, Color("ffab1c8c"), 1.96)
	var light := OmniLight3D.new()
	light.light_color = Color("ffae29")
	light.omni_range = 3.3
	light.light_energy = 2.1
	add_child(light)


func _process(delta: float) -> void:
	rotation.y += delta * 1.6
	position.y = 0.22 + 0.15 * sin(rotation.y * 1.6)
