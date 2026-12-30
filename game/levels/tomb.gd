extends Node3D

const Forms = preload("res://game/art/forms.gd")
const CELL := 5.4
const MAP: Array[String] = [
	"#############",
	"#.....G.....#",
	"#.###.#.###.#",
	"#...#...#...#",
	"###.#####.###",
	"#.*...#...*.#",
	"#.###.#.###.#",
	"#.....*.....#",
	"#.###...###.#",
	"#...##.##...#",
	"###.##P##.###",
	"#...........#",
	"#############",
]
const STONE := Color("746773")
const PLINTH := Color("4a424e")
const SAND := Color("ae8461")
const BRASS := Color("d49249")
const JADE := Color("19ddce")
const FIRE := Color("ff882c")

var spawn: Vector3
var gate: Vector3
var relics: Array[Vector3] = []
var _rng := RandomNumberGenerator.new()
var _blocks: Array[Transform3D] = []
var _colors: Array[Color] = []
var _lights: Array[OmniLight3D] = []
var _walls := StaticBody3D.new()
var _block_mesh := Forms.block()
var _flame_mesh := Forms.gem()
var _surfaces: Dictionary[Color, StandardMaterial3D] = {}


func cell_position(x: int, y: int) -> Vector3:
	return Vector3(x - 6, 0, y - 10) * CELL


func _ready() -> void:
	_rng.seed = 25
	add_child(_walls)
	_environment()
	_solid(cell_position(6, 6) + Vector3.DOWN * 0.2, Vector3(CELL * 13, 0.4, CELL * 13))
	for y in MAP.size():
		for x in MAP[y].length():
			var center := cell_position(x, y)
			match MAP[y][x]:
				"#":
					_wall(center, x, y)
					continue
				"P": spawn = center
				"G": gate = center + Vector3.FORWARD * 1.72
				"*": relics.append(center)
			_floor(center)
	for y: int in [2, 6, 10]:
		for x: int in [1, 11]:
			if MAP[y][x] != "#":
				_arch(cell_position(x, y), false)
	_arch(Vector3(0, 0, -6.85), false)
	_arch(gate, true)
	for side: int in [-1, 1]:
		_block(Vector3(side * 2.47, 1.39, -0.85), Vector3(0.53, 0.14, 0.14), PLINTH)
		_brazier(Vector3(side * 2.22, 1.91, -0.85))
		var stand := Vector3(side * 3.34, 0, -10.52)
		_solid(stand + Vector3.UP * 0.94, Vector3(0.82, 1.88, 0.82))
		_block(stand + Vector3.UP * 0.23, Vector3(1.06, 0.46, 1.06), PLINTH)
		_block(stand + Vector3.UP * 0.84, Vector3(0.68, 1.2, 0.68), STONE)
		_block(stand + Vector3.UP * 1.45, Vector3(0.8, 0.2, 0.8), SAND)
		_brazier(stand + Vector3.UP * 1.7)
		_brazier(Vector3(side * 1.77, 1.98, -18.65))
		for z: int in [-1, -7, -18]:
			_vines(Vector3(side * 2.27, 4.98, z))
		for i in 18:
			var pos := Vector3(side * _rng.randf_range(1.15, 2.39), 0, _rng.randf_range(-7.8, 2))
			_rock(pos)
	# The first fork has a carved sun visible above its relic.
	var wall := Vector3(0, 2.45, -18.76)
	_block(wall, Vector3(2.23, 2.23, 0.28), SAND, PI / 4)
	_block(wall + Vector3.BACK * 0.1, Vector3(1.94, 1.94, 0.31), PLINTH, PI / 4)
	for i in 8:
		var angle := TAU * i / 8.0
		_block(wall + Vector3(-sin(angle), cos(angle), 0.35) * 0.84, Vector3(0.1, 0.52, 0.15), BRASS, angle)
	_glow(wall + Vector3.BACK * 0.33, Vector3(0.54, 0.54, 0.12), JADE, PI / 4)
	_horizon()
	_batch()


func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("0a173d")
	sky_material.sky_horizon_color = Color("f09267")
	sky_material.sky_curve = 0.27
	sky_material.sun_angle_max = 7.0
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("97b1f8")
	env.ambient_light_energy = 0.34
	env.fog_enabled = true
	env.fog_density = 0.009
	env.fog_light_color = Color("645983")
	env.fog_sky_affect = 0.15
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-54, -33, 0)
	sun.light_color = Color("ffdfad")
	sun.light_energy = 0.38
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 52.0
	add_child(sun)


func _solid(pos: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = pos
	_walls.add_child(collider)


func _block(pos: Vector3, size: Vector3, color: Color, tilt: float = 0.0, yaw: float = 0.0) -> void:
	var axes := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, tilt) * Basis.from_scale(size)
	_blocks.append(Transform3D(axes, pos))
	_colors.append(color)


func _batch() -> void:
	var mat := Forms.material(Color.WHITE)
	mat.vertex_color_use_as_albedo = true
	_block_mesh.surface_set_material(0, mat)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = _block_mesh
	batch.instance_count = _blocks.size()
	for i in _blocks.size():
		batch.set_instance_transform(i, _blocks[i])
		batch.set_instance_color(i, _colors[i])
	var masonry := MultiMeshInstance3D.new()
	masonry.multimesh = batch
	add_child(masonry)
	_blocks.clear()
	_colors.clear()


func _glow(pos: Vector3, size: Vector3, color: Color, tilt: float = 0.0, flame: bool = false) -> void:
	if not _surfaces.has(color):
		_surfaces[color] = Forms.material(color, 3.1)
	var item := MeshInstance3D.new()
	item.mesh = _flame_mesh if flame else _block_mesh
	item.material_override = _surfaces[color]
	item.position = pos
	item.rotation.z = tilt
	item.scale = size
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)


func _floor(center: Vector3) -> void:
	_block(center + Vector3.DOWN * 0.15, Vector3(CELL, 0.23, CELL), Color("322b38"))
	for x in 4:
		for z in 4:
			var pos := center + Vector3(x - 1.5, 0, z - 1.5) * CELL / 4
			var shade := Color("8c7c79").lightened(_rng.randf_range(-0.095, 0.09))
			_block(pos + Vector3.DOWN * 0.076, Vector3(1.343, 0.15, 1.343), shade)
	for i in 4:
		_rock(center + Vector3(_rng.randf_range(-2.6, 2.6), 0, _rng.randf_range(-2.6, 2.6)))


func _rock(pos: Vector3) -> void:
	var r := _rng.randf_range(0.043, 0.185)
	_block(pos, Vector3(r * 1.4, r * 0.67, r), STONE.darkened(_rng.randf_range(0, 0.28)), 0.25, r * 30)


func _wall(center: Vector3, x: int, y: int) -> void:
	var h := _rng.randf_range(4.95, 5.45)
	_solid(center + Vector3.UP * h / 2, Vector3(CELL + 0.32, h, CELL + 0.32))
	_block(center + Vector3.UP * 2.4, Vector3(CELL, 4.82, CELL), PLINTH)
	_block(center + Vector3.UP * h * 0.5, Vector3(CELL - 0.1, h, CELL - 0.1), STONE)
	for dir: Vector2i in [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]:
		var p := Vector2i(x, y) + dir
		if p.x < 0 or p.y < 0 or p.x >= MAP.size() or p.y >= MAP.size() or MAP[p.y][p.x] == "#":
			continue
		var normal := Vector3(dir.x, 0, dir.y)
		var yaw := atan2(normal.x, normal.z)
		var across := normal.cross(Vector3.UP)
		var base := center + normal * (CELL * 0.5)
		for row in 6:
			var count := 3 + row % 2
			var width := CELL / count
			for j in count:
				var at := base + across * ((j + 0.5) * width - 2.7)
				var shade := STONE.lightened(_rng.randf_range(-0.1, 0.17))
				_block(at + Vector3.UP * (row * 0.748 + 0.53), Vector3(width - 0.012, 0.74, _rng.randf_range(0.22, 0.34)), shade, 0, yaw)
		for height: float in [0.24, 4.49]:
			_block(base + Vector3.UP * height, Vector3(CELL, 0.44, 0.58), PLINTH, 0, yaw)
			_block(base + Vector3.UP * (height + 0.24), Vector3(CELL, 0.1, 0.61), SAND, 0, yaw)
		_block(base + Vector3.UP * 4.91, Vector3(CELL, 0.31, 0.76), STONE, 0, yaw)
		var column := base + across * 2.39
		_block(column + Vector3.UP * 2.45, Vector3(0.54, 4.9, 0.74), STONE.lightened(0.12), 0, yaw)
		for height: float in [0.47, 3.85, 4.13]:
			_block(column + Vector3.UP * height, Vector3(0.73, 0.21, 0.91), SAND, 0, yaw)
		if _rng.randf() < 0.29:
			_vines(column + Vector3.UP * 4.8 + normal * 0.44)
		if (x + y * 2) % 4 == 1 and y < 7:
			_block(base + normal * 0.24 + Vector3.UP * 1.6, Vector3(0.14, 0.14, 0.48), PLINTH, 0, yaw)
			_brazier(base + normal * 0.42 + Vector3.UP * 2.1)


func _vines(start: Vector3) -> void:
	for j in 5:
		var pos := start + Vector3(_rng.randf_range(-0.31, 0.31), 0, _rng.randf_range(-0.43, 0.43))
		var count := _rng.randi_range(3, 11)
		for i in count:
			var leaf := Color("315445").lightened(_rng.randf_range(-0.18, 0.14))
			_block(pos, Vector3(0.22, 0.32, 0.11), leaf, -0.46 if i % 2 else 0.46, j * 1.31)
			pos += Vector3(_rng.randf_range(-0.07, 0.07), -0.176, _rng.randf_range(-0.07, 0.07))


func _arch(center: Vector3, exit_gate: bool) -> void:
	for side: int in [-1, 1]:
		var foot := center + Vector3(side * 2.17, 0, 0)
		_solid(foot + Vector3.UP * 1.9, Vector3(0.86, 3.8, 0.89))
		_block(foot + Vector3.UP * 1.8, Vector3(0.81, 3.6, 0.85), SAND)
		_block(foot + Vector3.UP * 1.96, Vector3(0.57, 2.67, 0.93), PLINTH)
		for y: float in [0.26, 0.61, 3.32, 3.62]:
			_block(foot + Vector3.UP * y, Vector3(1.14, 0.23, 1.17), SAND)
		for j in 3:
			_glow(foot + Vector3(0, 1.38 + 0.55 * j, 0.48), Vector3(0.166, 0.166, 0.047), JADE, PI / 4)
		_block(foot + Vector3(-0.45 * side, 3.81, 0), Vector3(1.28, 0.6, 0.86), SAND, side * PI / 4)
	_block(center + Vector3.UP * 4.46, Vector3(5.44, 0.83, 1.03), SAND)
	_block(center + Vector3.UP * 4.98, Vector3(5.65, 0.25, 1.35), PLINTH)
	_block(center + Vector3.UP * 4.47, Vector3(4.18, 0.49, 1.07), PLINTH)
	_solid(center + Vector3.UP * 4.51, Vector3(5.42, 0.99, 1.1))
	for i in range(-3, 4):
		_block(center + Vector3(i * 0.49, 4.46, 0.55), Vector3(0.22, 0.22, 0.09), BRASS, PI / 4)
	if exit_gate:
		_glow(center + Vector3.UP * 1.99, Vector3(3.46, 4, 0.33), JADE)
		_lamp(center + Vector3(0, 1.6, 1.4), JADE, 6.0)


func _lamp(pos: Vector3, color: Color, distance: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.light_color = color
	lamp.omni_range = distance
	lamp.position = pos
	lamp.light_energy = 3.2
	add_child(lamp)
	_lights.append(lamp)


func _brazier(pos: Vector3) -> void:
	Forms.halo(self, pos + Vector3.UP * 0.39, Color("ff720a9a"), 2.4)
	_block(pos - Vector3.UP * 0.45, Vector3(0.17, 0.97, 0.17), Color("40242b"))
	_block(pos - Vector3.UP * 0.7, Vector3(0.25, 0.12, 0.25), BRASS)
	_block(pos - Vector3.UP * 0.11, Vector3(0.45, 0.2, 0.45), BRASS)
	_block(pos, Vector3(0.54, 0.15, 0.54), PLINTH)
	_glow(pos + Vector3.UP * 0.39, Vector3(0.4, 0.96, 0.4), Color("fc4f0f"), -0.16, true)
	_glow(pos + Vector3(0.1, 0.26, 0.01), Vector3(0.35, 0.68, 0.38), FIRE, 0.21, true)
	_glow(pos + Vector3.UP * 0.24, Vector3(0.56, 0.45, 0.56), Color("ffb72d"), 0.11, true)
	_lamp(pos + Vector3.UP * 0.52, FIRE, 4.2)


func _horizon() -> void:
	for i in 45:
		var angle := TAU * i / 45.0
		var height := _rng.randf_range(9, 27)
		var pos := cell_position(6, 6) + Vector3(49 * cos(angle), 0, 49 * sin(angle))
		_block(pos, Vector3(9, height * 2, 8), Color("403853"), _rng.randf_range(-0.13, 0.13), angle)
		_block(pos + Vector3.UP * height, Vector3(5, 1, 6), Color("403853"), 0, angle)


func _process(_delta: float) -> void:
	var time := Time.get_ticks_msec() * 0.001
	var camera := get_viewport().get_camera_3d()
	for i in _lights.size():
		# Keep nearby lights within the compatibility renderer's per-mesh budget.
		if camera:
			_lights[i].visible = _lights[i].global_position.distance_squared_to(camera.global_position) < 225
		_lights[i].light_energy = 1.48 + 0.17 * sin(time * 12 + i) + 0.11 * cos(time * 23)
