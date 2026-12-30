extends RefCounted

# Join horizontal rings into a flat-shaded solid. Each ring holds height,
# half-width, half-depth and a forward/back offset in local space.
static func loft(rings: Array[Vector4], sides: int = 10, square: bool = false) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	var outline: Array[Vector2] = []
	if square:
		outline = [
			Vector2(0.9, 1), Vector2(1, 0.9), Vector2(1, -0.9), Vector2(0.9, -1),
			Vector2(-0.9, -1), Vector2(-1, -0.9), Vector2(-1, 0.9), Vector2(-0.9, 1)
		]
	else:
		for i in sides:
			var a := TAU * i / sides
			outline.append(Vector2(sin(a), cos(a)))
	var previous: Array[Vector3] = []
	for ring in rings:
		var row: Array[Vector3] = []
		for point in outline:
			row.append(Vector3(ring.y * point.x, ring.x, ring.z * point.y + ring.w))
		for i in row.size():
			var j := (i + 1) % row.size()
			if previous.is_empty():
				_triangle(tool, Vector3(0, ring.x, ring.w), row[i], row[j])
			else:
				_triangle(tool, previous[i], row[i], row[j])
				_triangle(tool, previous[i], row[j], previous[j])
		previous = row
	var last := rings.back() as Vector4
	for i in previous.size():
		_triangle(tool, Vector3(0, last.x, last.w), previous[(i + 1) % previous.size()], previous[i])
	tool.generate_normals()
	return tool.commit()


static func _triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)


static func block() -> ArrayMesh:
	return loft([
		Vector4(-0.5, 0.46, 0.46, 0), Vector4(-0.44, 0.5, 0.5, 0),
		Vector4(0.44, 0.5, 0.5, 0), Vector4(0.5, 0.46, 0.46, 0)
	], 8, true)


static func gem() -> ArrayMesh:
	return loft([
		Vector4(-0.5, 0.01, 0.01, 0), Vector4(0.08, 0.34, 0.34, 0),
		Vector4(0.23, 0.3, 0.3, 0), Vector4(0.5, 0.015, 0.015, 0)
	], 6)


static func halo(parent: Node3D, pos: Vector3, color: Color, size: float) -> void:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.26), Color.TRANSPARENT])
	gradient.offsets = PackedFloat32Array([0.0, 0.38, 1.0])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1, 0.5)
	var surface := StandardMaterial3D.new()
	surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	surface.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	surface.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	surface.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	surface.albedo_texture = texture
	surface.albedo_color = color
	var plane := QuadMesh.new()
	plane.size = Vector2.ONE * size
	plane.material = surface
	var glow := MeshInstance3D.new()
	glow.mesh = plane
	glow.position = pos
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(glow)


static func material(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.albedo_color = color
	surface.roughness = 0.85
	if glow > 0:
		surface.emission_enabled = true
		surface.emission = color
		surface.emission_energy_multiplier = glow
	return surface
