extends Node3D

const Run = preload("res://game/run.gd")
const COLORS: Array[Color] = [Color("ffffff"), Color("64ffae"), Color("51ceff"), Color("ff8050")]
const BRAZIERS: Array[Vector2i] = [
	Vector2i(0, 5), Vector2i(24, 5), Vector2i(0, 12), Vector2i(24, 12),
	Vector2i(6, 8), Vector2i(18, 8), Vector2i(6, 0), Vector2i(18, 0),
	Vector2i(5, 16), Vector2i(19, 16),
]
var camera := Camera3D.new()
var stones: Array[Transform3D] = []
var tints: Array[Color] = []
var traps: Dictionary[Vector2i, Node3D] = {}
var flames: Array[OmniLight3D] = []
var rng := RandomNumberGenerator.new()


func build(run: Run) -> void:
	rng.seed = 17
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 17.7
	camera.position = Vector3(12, 32, 36)
	camera.look_at(Vector3(12, 0, 8))
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("0e0c1e")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b7acff")
	env.ambient_light_energy = 0.42
	camera.environment = env
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-58, -32, 0)
	moon.light_color = Color("d2dfff")
	moon.light_energy = 0.84
	moon.shadow_enabled = true
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(moon)

	block(Vector3(12, -0.44, 8), Vector3(25.1, 0.68, 17.1), Color("181427"))
	for y in run.MAP.size():
		for x in run.MAP[y].length():
			var p := Vector2i(x, y)
			var at := Vector3(x, 0, y)
			if run.floor_at(p):
				block(at + Vector3.DOWN * 0.06, Vector3(0.97, 0.12, 0.97), Color("242037").lightened(rng.randf_range(0, 0.04)))
				if p in run.gates:
					gate(at, COLORS[run.gates[p]])
				elif p in run.spikes:
					trap(at, p)
			else:
				wall(at, p in BRAZIERS)
	batch_stonework()


func block(at: Vector3, size: Vector3, tint: Color) -> void:
	stones.append(Transform3D(Basis.from_scale(size), at))
	tints.append(tint)


# All static masonry shares one draw batch.
func batch_stonework() -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	var boxes := MultiMesh.new()
	boxes.transform_format = MultiMesh.TRANSFORM_3D
	boxes.use_colors = true
	boxes.mesh = BoxMesh.new()
	boxes.mesh.material = material
	boxes.instance_count = stones.size()
	for i in stones.size():
		boxes.set_instance_transform(i, stones[i])
		boxes.set_instance_color(i, tints[i])
	var masonry := MultiMeshInstance3D.new()
	masonry.multimesh = boxes
	add_child(masonry)
	stones.clear()
	tints.clear()


func wall(at: Vector3, brazier: bool) -> void:
	var color := Color("5a517e").darkened(rng.randf_range(0.0, 0.13))
	block(at + Vector3.UP * 0.16, Vector3(0.99, 0.55, 0.99), Color("42395d"))
	block(at + Vector3.UP * 0.45, Vector3(0.98, 0.12, 0.98), color)
	block(at + Vector3.UP * 0.52, Vector3(0.89, 0.06, 0.89), color.lightened(0.035))
	if brazier:
		block(at + Vector3.UP * 0.66, Vector3(0.58, 0.24, 0.58), Color("342441"))
		block(at + Vector3.UP * 0.82, Vector3(0.64, 0.1, 0.64), Color("ad603f"))
		flames.append(light(at + Vector3.UP * 1.23, Color("ff8740")))
	elif rng.randf() < 0.25:
		for j in 3:
			var chip := Vector3(rng.randf_range(-0.33, 0.33), 0.55, rng.randf_range(-0.33, 0.33))
			block(at + chip, Vector3(0.13, 0.015, 0.08), color.darkened(0.13))


func light(at: Vector3, tint: Color) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = tint
	lamp.omni_range = 2.5
	lamp.light_energy = 3.0
	add_child(lamp)
	return lamp


func gate(at: Vector3, tint: Color) -> void:
	for side: float in [-0.45, 0.45]:
		block(at + Vector3(side, 0.65, -0.31), Vector3(0.21, 1.3, 0.45), tint)
		block(at + Vector3(side, 0.14, -0.31), Vector3(0.3, 0.28, 0.54), tint.darkened(0.35))
	block(at + Vector3(0, 1.3, -0.31), Vector3(1.24, 0.24, 0.58), tint)
	block(at + Vector3(0, 0.61, -0.43), Vector3(0.75, 1.2, 0.15), Color("121124"))
	light(at + Vector3(0, 0.8, 0.03), tint)


func trap(at: Vector3, p: Vector2i) -> void:
	block(at + Vector3.UP * 0.02, Vector3(0.84, 0.05, 0.84), Color("291a35"))
	var rack := Node3D.new()
	add_child(rack)
	rack.position = at
	traps[p] = rack
	var spike := CylinderMesh.new()
	spike.top_radius = 0.0
	spike.bottom_radius = 0.15
	spike.height = 0.74
	spike.radial_segments = 5
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("ff4563")
	material.emission_enabled = true
	material.emission = Color("ff1035")
	spike.material = material
	for x: float in [-0.21, 0.21]:
		for z: float in [-0.21, 0.21]:
			var tooth := MeshInstance3D.new()
			tooth.mesh = spike
			tooth.position = Vector3(x, 0.37, z)
			rack.add_child(tooth)


func animate(run: Run) -> void:
	for p in traps:
		var phase: float = run.trap_phase(p)
		traps[p].position.y = 0.0 if phase >= run.TRAP_UP else (-0.44 if phase >= run.WARNING else -0.58)
	for i in flames.size():
		flames[i].light_energy = 2.6 + 0.4 * sin(Time.get_ticks_msec() * 0.009 + i)
