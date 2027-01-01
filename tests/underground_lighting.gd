extends SceneTree

const Preview = preload("res://tests/lighting_preview.tscn")
const LightingPreview = preload("res://tests/lighting_preview.gd")
const Stone = preload("res://game/lighting/baked_stone.tres")

var failed := false


func _initialize() -> void:
	_verify.call_deferred()


func _verify() -> void:
	var preview := Preview.instantiate() as LightingPreview
	root.add_child(preview)
	var lighting := preview.lighting
	var environment := (lighting.get_node("Ambient") as WorldEnvironment).environment
	_check(environment.ambient_light_source == Environment.AMBIENT_SOURCE_COLOR,
			"Use underground ambient light")
	_check(root.positional_shadow_atlas_size <= 512, "Oversized shadow atlas")
	_check(lighting.key.shadow_enabled and lighting.key.shadow_caster_mask == 2,
			"Only the runner should cast a live shadow")
	_check(lighting.rim.light_cull_mask == 2, "The rim should only light the runner")
	var parts := preview.runner.model.find_children("*", "MeshInstance3D", true, false)
	_check(not parts.is_empty(), "The preview needs an actor")
	for mesh: MeshInstance3D in parts:
		_check(mesh.get_layer_mask_value(2), "Actor missing from rim and shadow layer")
	for light: Light3D in preview.find_children("*", "Light3D", true, false):
		_check(not light is DirectionalLight3D, "Unexpected directional light")
		_check(light == lighting.key or not light.shadow_enabled, "Extra shadow pass")
	for bay: Node3D in preview.get_node("Bays").get_children():
		var torch := bay.get_node("Torch") as OmniLight3D
		var cutoff := torch.distance_fade_begin + torch.distance_fade_length
		_check(torch.distance_fade_enabled and cutoff <= 9.0,
				"Distant torches should use baked light only")
	_check_wall(preview.get_node("Bays/Section1/Stone/TorchHall"), Vector3.AXIS_Z)
	_check_wall(preview.get_node("BackWall/Stone/Sanctuary"), Vector3.AXIS_X)
	for name: String in ["WestWarden", "EastWarden"]:
		var statue := preview.get_node("Set/" + name + "/Warden") as Node3D
		var blocker := preview.get_node("Set/" + name + "/Blocker") as CollisionShape3D
		var pedestal := blocker.shape as BoxShape3D
		var foot := blocker.global_position - Vector3.UP * pedestal.size.y * 0.5
		_check(statue.global_position.is_equal_approx(foot), name + " moved off its blocker")
		_check(statue.global_basis.is_equal_approx(blocker.global_basis), name + " rotation mismatch")
	var texture := Stone.get_shader_parameter(&"sandstone") as Texture2D
	_check(texture != null, "Missing sandstone detail texture")
	var toggle := InputEventKey.new()
	toggle.keycode = KEY_L
	toggle.pressed = true
	root.push_input(toggle, true)
	_check(is_equal_approx(root.scaling_3d_scale, 0.8), "Low power should scale 3D rendering")
	_check(not lighting.key.shadow_enabled and root.msaa_3d == Viewport.MSAA_DISABLED,
			"Low power should skip live shadows and MSAA")
	Input.action_press(&"move_forward")
	for tick in 196:
		if tick == 40:
			Input.action_press(&"jump")
		elif tick == 41:
			Input.action_release(&"jump")
		elif tick == 60:
			_check(preview.runner.position.y > 0.8, "Runner should be airborne")
			_check(is_zero_approx(lighting.position.y), "Lights should stay level during jumps")
		await physics_frame
	Input.action_release(&"move_forward")
	_check(preview.runner.position.z < -17.0, "The preview should have a clear running lane")
	_check(lighting.contact.visible, "Low power needs a contact shadow")
	_check(is_equal_approx(lighting.position.z, preview.runner.position.z), "Lights fell behind")
	root.push_input(toggle, true)
	_check(is_equal_approx(root.scaling_3d_scale, 1.0), "Restore native resolution")
	_check(lighting.key.shadow_enabled, "Restore live shadows")
	preview.free()
	if not failed:
		print("Underground lighting, baked mesh, both quality modes and running lane passed")
	quit(1 if failed else 0)


func _check_wall(structure: MeshInstance3D, axis: int) -> void:
	var shell := structure.mesh as ArrayMesh
	var attributes := shell.surface_get_format(0)
	_check(shell.get_surface_count() == 1, "Keep each wall in a single mesh surface")
	_check(absf(shell.get_aabb().size[axis] - 5.0) < 0.001, "Wall should fit the 5 m grid")
	_check((attributes & Mesh.ARRAY_FORMAT_COLOR) != 0, "Missing baked light")
	_check((attributes & Mesh.ARRAY_FORMAT_TEX_UV) != 0, "Missing sandstone UVs")
	_check(structure.material_override == Stone, "Walls should share the stone material")
	_check(structure.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "Static shadow pass")
	if axis == Vector3.AXIS_Z:
		# The collision rails cannot detect a misplaced arch in the visual mesh.
		var vertices: PackedVector3Array = shell.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for point in vertices:
			if absf(point.x) < 1.3 and point.y > 0.1 and point.y < 3.3:
				_check(false, "Torch bay geometry intrudes on the jump path at %s" % point)
				break


func _check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true
