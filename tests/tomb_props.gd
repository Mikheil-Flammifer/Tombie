extends SceneTree

const Gallery = preload("res://tests/prop_gallery.tscn")
const HEIGHTS: Dictionary[String, float] = {
	"JackalGuardian": 3.60, "FalconGuardian": 3.46,
	"SunSarcophagus": 2.38, "BrokenSarcophagus": 2.38,
	"BoneScatter": 0.07, "BuriedRibs": 0.25, "FallenSentinel": 0.24,
}

var failed := false


func _initialize() -> void:
	_check_gallery.call_deferred()


func _check_gallery() -> void:
	var gallery := Gallery.instantiate()
	root.add_child(gallery)
	var exhibits := gallery.get_node("Exhibits")
	_check(exhibits.get_child_count() == HEIGHTS.size(), "Missing exhibits")
	for name: String in HEIGHTS:
		var prop := exhibits.get_node(name) as Node3D
		_check(prop.has_node("Visual"), name + " needs a replaceable visual")
		_check(prop.find_children("*", "CollisionObject3D", true, false).is_empty(),
				name + " should be decoration only")
		var bounds := _local_bounds(prop)
		_check(absf(bounds.position.y) < 0.003, name + " should sit on the floor")
		_check(absf(bounds.size.y - HEIGHTS[name]) < 0.02, name + " scale changed")
		if name.ends_with("Sarcophagus"):
			_check(absf(bounds.end.z) < 0.003, name + " back should meet the wall at Z = 0")
		var spot := prop.transform
		gallery.display(prop.get_index() + 1)
		for other: Node3D in exhibits.get_children():
			_check(other.visible == (other == prop), name + " should be isolated")
		gallery.display(0)
		_check(prop.transform.is_equal_approx(spot), name + " did not return to its place")
	gallery.free()
	if not failed:
		print("Tomb props passed (7 models, materials, pivots and gallery)")
	quit(1 if failed else 0)


func _local_bounds(prop: Node3D) -> AABB:
	var bounds := AABB()
	var inverse := prop.global_transform.affine_inverse()
	for part: MeshInstance3D in prop.get_node("Visual").find_children("*", "MeshInstance3D", true, false):
		var box: AABB = (inverse * part.global_transform) * part.get_aabb()
		bounds = box if bounds == AABB() else bounds.merge(box)
		for index in part.mesh.get_surface_count():
			var material := part.get_active_material(index) as StandardMaterial3D
			var painted: bool = ((part.mesh as ArrayMesh).surface_get_format(index) & Mesh.ARRAY_FORMAT_COLOR) != 0
			_check(painted and material != null and material.vertex_color_use_as_albedo,
					"%s/%s surface %d lost its vertex paint" % [prop.name, part.name, index])
	return bounds


func _check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true
