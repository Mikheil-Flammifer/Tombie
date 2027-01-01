extends Node3D

## Standalone F6 model viewer. The order of the exhibits sets their number keys.
@onready var exhibits: Node3D = $Exhibits
@onready var camera: Camera3D = $Camera
@onready var hint: Label = $Hint

var _spots: Array[Transform3D] = []
var _bounds: Array[AABB] = []
var _focus: int = 0
var _target := Vector3.ZERO
var _pitch: float
var _yaw: float
var _distance: float
var _zoom: float


func _ready() -> void:
	get_viewport().msaa_3d = Viewport.MSAA_4X
	for prop: Node3D in exhibits.get_children():
		_spots.append(prop.transform)
		# The two extra gallery lights illuminate only the exhibits.
		var bounds := AABB()
		for mesh: MeshInstance3D in prop.find_children("*", "MeshInstance3D", true, false):
			mesh.set_layer_mask_value(2, true)
			var local := prop.global_transform.affine_inverse() * mesh.global_transform
			var box: AABB = local * mesh.get_aabb()
			bounds = box if bounds == AABB() else bounds.merge(box)
		_bounds.append(bounds)
		var shade := $Contact.duplicate() as MeshInstance3D
		prop.add_child(shade)
		shade.position = bounds.get_center() * Vector3(1, 0, 1) + Vector3.UP * 0.004
		shade.scale = Vector3(bounds.size.x * 1.86, 1, bounds.size.z * 1.96)
		shade.show()
	display(0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_0 and event.keycode <= KEY_0 + exhibits.get_child_count():
			display(event.keycode - KEY_0)
		elif event.keycode == KEY_H:
			hint.visible = not hint.visible
	if _focus == 0:
		return
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_yaw -= event.relative.x * 0.008
		_pitch = clampf(_pitch + event.relative.y * 0.006, 0.03, 1.5)
		_frame_camera()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom = maxf(0.45, _zoom * 0.9)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom = minf(1.22, _zoom / 0.9)
		_frame_camera()


func display(index: int) -> void:
	if index < 0 or index > exhibits.get_child_count():
		return
	_focus = index
	for prop: Node3D in exhibits.get_children():
		prop.visible = index == 0 or prop.get_index() == index - 1
		prop.transform = _spots[prop.get_index()]
	if index == 0:
		hint.text = "1–7   Inspect a prop       ·       H   Hide help"
		camera.position = Vector3(0, 2.65, 7.74)
		camera.look_at(Vector3(0, 1.355, 0))
		return
	var model := exhibits.get_child(index - 1) as Node3D
	var size := _bounds[index - 1].size
	var low := size.y < 0.5
	_target = Vector3.UP * maxf(0.08, size.y * 0.5)
	_distance = maxf(maxf(size.x, size.z), size.y) * 1.85
	_yaw = 0.28 if not low else 0.18
	if model.name == &"FallenSentinel":
		_yaw += PI
	_pitch = 1.0 if low else 0.1
	_zoom = 1.0
	hint.text = ("%s     ·     Drag to rotate     ·     Scroll to zoom     ·     0   Gallery     ·     H   Hide help"
			% model.name.capitalize())
	_frame_camera()


func _frame_camera() -> void:
	camera.position = _target + Vector3.BACK.rotated(Vector3.RIGHT, -_pitch) * _distance * _zoom
	camera.look_at(_target)
	var model := exhibits.get_child(_focus - 1) as Node3D
	model.rotation.y = PI + _yaw
	# A sarcophagus pivots against the wall. Turn it about its middle for inspection.
	model.position = -(model.basis * _bounds[_focus - 1].get_center()) * Vector3(1, 0, 1)
