extends Node3D

const Forms = preload("res://game/art/forms.gd")
const SKIN := Color("bc714a")
const HAIR := Color("2a1922")
const CLOTH := Color("27314a")
const LEATHER := Color("59342b")
const GOLD := Color("ffb543")

@export_group("Clothing")
@export var tunic_color := Color("138d98")
@export var trim_color := Color("75e3d5")
@export var scarf_color := Color("e84124")
@export var scarf_edge_color := Color("ff662d")

var _hips := Node3D.new()
var _chest := Node3D.new()
var _head := Node3D.new()
var _scarf := Node3D.new()
var _arms: Array[Node3D] = []
var _elbows: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _knees: Array[Node3D] = []
var _phase := 0.0
var _stride := 0.0
var _air_blend := 0.0
var _rise_blend := 0.0
var _landing := 0.0
var _box := Forms.block()
var _materials: Dictionary[Color, StandardMaterial3D] = {}


func _ready() -> void:
	add_child(_hips)
	_hips.add_child(_chest)
	_chest.add_child(_head)
	_chest.add_child(_scarf)
	_head.position.y = 0.635
	_scarf.position = Vector3(-0.07, 0.56, 0.13)
	_torso()
	_face()
	for side: int in [-1, 1]:
		_limb_pair(side)
	reset_pose()


func _part(parent: Node3D, mesh: Mesh, color: Color, pos: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	if not _materials.has(color):
		_materials[color] = Forms.material(color)
	part.mesh = mesh
	part.material_override = _materials[color]
	part.position = pos
	parent.add_child(part)
	return part


func _detail(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var part := _part(parent, _box, color, pos)
	part.scale = size
	return part


func _band(parent: Node3D, y: float, height: float, radius: float, color: Color) -> void:
	_part(parent, Forms.loft([
		Vector4(y, radius, radius, 0), Vector4(y + height, radius, radius, 0)
	]), color, Vector3.ZERO)


func _torso() -> void:
	_part(_chest, Forms.loft([
		Vector4(-0.09, 0.205, 0.145, 0), Vector4(0.14, 0.158, 0.119, 0),
		Vector4(0.39, 0.223, 0.155, -0.018), Vector4(0.495, 0.23, 0.12, 0),
		Vector4(0.57, 0.095, 0.095, 0)
	]), tunic_color, Vector3.ZERO)
	_detail(_chest, Vector3(0, 0.062, 0), Vector3(0.38, 0.084, 0.283), LEATHER)
	_detail(_chest, Vector3(0, 0.062, -0.147), Vector3(0.10, 0.063, 0.018), GOLD)
	_detail(_chest, Vector3(0.2, 0.025, 0.05), Vector3(0.105, 0.15, 0.135), Color("995230"))
	_detail(_chest, Vector3(0.2, 0.05, 0.123), Vector3(0.104, 0.055, 0.026), LEATHER)
	for side: int in [-1, 1]:
		var strap := _detail(_chest, Vector3(side * 0.131, 0.343, 0), Vector3(0.043, 0.377, 0.265), LEATHER)
		strap.rotation.z = -side * 0.128
		_detail(_chest, Vector3(side * 0.124, 0.347, -0.143), Vector3(0.05, 0.035, 0.018), GOLD)
	# Leather day pack with a flap, twin straps and a brass sun clasp.
	_detail(_chest, Vector3(0, 0.298, 0.169), Vector3(0.296, 0.321, 0.152), LEATHER)
	_detail(_chest, Vector3(0, 0.367, 0.211), Vector3(0.306, 0.158, 0.113), Color("a95731"))
	for side: int in [-1, 1]:
		_detail(_chest, Vector3(side * 0.096, 0.305, 0.254), Vector3(0.025, 0.299, 0.036), Color("43232a"))
	_detail(_chest, Vector3(0, 0.316, 0.276), Vector3(0.06, 0.06, 0.018), GOLD).rotation.z = PI / 4
	_band(_chest, 0.528, 0.108, 0.085, SKIN)
	_band(_chest, 0.515, 0.078, 0.159, scarf_color)
	_band(_chest, 0.57, 0.035, 0.15, scarf_edge_color)
	_detail(_scarf, Vector3(-0.066, -0.17, 0.081), Vector3(0.113, 0.39, 0.028), scarf_color).rotation = Vector3(-0.45, 0, -0.37)
	_detail(_scarf, Vector3(-0.125, -0.29, 0.145), Vector3(0.114, 0.023, 0.03), GOLD).rotation = Vector3(-0.45, 0, -0.37)


func _face() -> void:
	_part(_head, Forms.loft([
		Vector4(-0.04, 0.066, 0.091, -0.04), Vector4(0.044, 0.122, 0.122, -0.023),
		Vector4(0.167, 0.128, 0.136, -0.01), Vector4(0.237, 0.091, 0.098, 0)
	]), SKIN, Vector3.ZERO)
	_part(_head, Forms.loft([
		Vector4(0.025, 0.098, 0.079, 0.067), Vector4(0.143, 0.149, 0.163, 0.012),
		Vector4(0.231, 0.145, 0.149, 0.01), Vector4(0.28, 0.07, 0.078, 0.026)
	]), HAIR, Vector3.ZERO)
	for side: int in [-1, 1]:
		_detail(_head, Vector3(0.124 * side, 0.065, 0.005), Vector3(0.048, 0.066, 0.04), SKIN)
		_detail(_head, Vector3(0.132 * side, 0.045, 0.015), Vector3(0.024, 0.032, 0.024), GOLD)
		_detail(_head, Vector3(0.054 * side, 0.08, -0.136), Vector3(0.025, 0.035, 0.018), HAIR)
		_detail(_head, Vector3(0.052 * side, 0.114, -0.134), Vector3(0.055, 0.012, 0.018), HAIR)
	_detail(_head, Vector3(0, 0.049, -0.143), Vector3(0.032, 0.042, 0.03), SKIN)
	_detail(_head, Vector3(0, 0.013, -0.134), Vector3(0.048, 0.009, 0.009), LEATHER)
	_band(_head, 0.145, 0.038, 0.162, scarf_color)
	_part(_head, Forms.loft([
		Vector4(-0.083, 0.05, 0.047, 0), Vector4(-0.03, 0.096, 0.094, 0),
		Vector4(0.042, 0.094, 0.084, 0), Vector4(0.085, 0.05, 0.046, 0)
	]), HAIR, Vector3(0, 0.242, 0.14))


func _joint(parent: Node3D, offset: Vector3) -> Node3D:
	var joint := Node3D.new()
	parent.add_child(joint)
	joint.position = offset
	return joint


func _limb_pair(side: int) -> void:
	var arm := _joint(_chest, Vector3(side * 0.233, 0.455, 0))
	var elbow := _joint(arm, Vector3(0, -0.31, 0))
	_arms.append(arm)
	_elbows.append(elbow)
	arm.rotation.z = side * 0.12
	_band(arm, -0.335, 0.25, 0.058, SKIN)
	_band(arm, -0.194, 0.241, 0.086, tunic_color)
	_band(arm, -0.195, 0.038, 0.088, trim_color)
	_band(elbow, -0.252, 0.283, 0.055, SKIN)
	_band(elbow, -0.26, 0.147, 0.06, LEATHER)
	_band(elbow, -0.141, 0.021, 0.063, GOLD)
	_detail(elbow, Vector3(0, -0.302, -0.01), Vector3(0.103, 0.135, 0.124), SKIN)

	var leg := _joint(_hips, Vector3(side * 0.102, 0, 0))
	var knee := _joint(leg, Vector3(0, -0.405, 0))
	_legs.append(leg)
	_knees.append(knee)
	_part(leg, Forms.loft([
		Vector4(-0.455, 0.078, 0.085, 0), Vector4(-0.12, 0.1, 0.118, 0),
		Vector4(0.04, 0.092, 0.099, 0)
	]), CLOTH, Vector3.ZERO)
	_band(leg, -0.27, 0.041, 0.104, LEATHER)
	_band(knee, -0.38, 0.417, 0.078, CLOTH)
	_band(knee, -0.416, 0.315, 0.084, LEATHER)
	_band(knee, -0.163, 0.067, 0.092, Color("995230"))
	_detail(knee, Vector3(0, -0.395, -0.049), Vector3(0.17, 0.147, 0.276), LEATHER)
	_detail(knee, Vector3(0, -0.452, -0.049), Vector3(0.175, 0.041, 0.28), HAIR)


func reset_pose() -> void:
	_phase = 0.0
	_stride = 0.0
	_air_blend = 0.0
	_rise_blend = 0.0
	_landing = 0.0
	animate(0, 0, 0, true, 0)


func animate(delta: float, speed: float, vertical: float, grounded: bool, impact: float) -> void:
	_stride = move_toward(_stride, speed, delta * 7.0)
	_air_blend = move_toward(_air_blend, 0.0 if grounded else 1.0, delta * 12.0)
	if not grounded:
		_rise_blend = smoothstep(-1.8, 1.8, vertical)
	_landing = move_toward(_landing, 0.0, delta * 6.0)
	if grounded and impact > 2.0:
		_landing = clampf(impact / 7.0, 0.0, 1.0)
	var compression := sin(_landing * PI) * (1.0 - _air_blend)
	_phase += delta * lerpf(2.4, 18.0, _stride)
	var ground_stride := _stride * (1.0 - _air_blend)
	var swing := sin(_phase) * ground_stride
	var bob := ground_stride * (0.024 - 0.048 * cos(2.0 * _phase))
	_hips.position.y = 0.883 + 0.006 * sin(_phase) + bob - 0.065 * compression
	_chest.rotation = Vector3(-0.155 * _stride - 0.17 * compression, -0.208 * swing, 0.032 * swing)
	_head.rotation = Vector3(0.11 * _stride, 0.15 * swing, 0)
	_scarf.rotation.x = -0.5 * _stride - 0.1 * sin(_phase * 2)
	for i in 2:
		var phase := _phase + PI * i
		var bend := maxf(0, cos(phase + 0.4))
		var thigh := 0.055 + _stride * (0.1 + 0.68 * sin(phase) + 0.47 * bend)
		var knee := -0.11 - _stride * (0.17 + 1.32 * bend)
		var arm := -0.11 - _stride * (0.35 + 0.91 * sin(phase))
		var air_thigh := lerpf(0.44, 1.23, _rise_blend) if i == 0 else lerpf(0.08, -0.28, _rise_blend)
		var air_arm := lerpf(-0.32, -0.85, _rise_blend) if i == 0 else lerpf(0.18, 0.95, _rise_blend)
		_legs[i].rotation.x = lerpf(thigh, air_thigh, _air_blend) + compression * 0.31
		_knees[i].rotation.x = lerpf(knee, lerpf(-0.47, -1.1, _rise_blend), _air_blend) - compression * 0.62
		_arms[i].rotation.x = lerpf(arm, air_arm, _air_blend)
		_arms[i].rotation.z = (1.0 if i == 1 else -1.0) * (0.12 + _air_blend * (0.46 - _rise_blend * 0.31))
		_elbows[i].rotation.x = 0.21 + _stride * (1.03 - 0.18 * sin(phase))
