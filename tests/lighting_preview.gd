extends Node3D

## F6 lighting test. Walk either way to compare the same torch from different distances.
const UndergroundLighting = preload("res://game/lighting/underground_lighting.gd")
const Runner = preload("res://game/player/runner.gd")

@onready var runner: Runner = $Runner
@onready var camera: Camera3D = $Camera
@onready var lighting: UndergroundLighting = $Lighting
@onready var help: Label = $Help


func _ready() -> void:
	lighting.bind_actor(runner.model)
	for mesh: MeshInstance3D in $Set.find_children("*", "MeshInstance3D", true, false):
		mesh.set_layer_mask_value(3, true)
	restart()
	set_low_power(false)


func restart() -> void:
	runner.reset_at(Vector3(0, 0, 1.54))
	_follow()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart"):
		restart()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_L:
			set_low_power(lighting.key.shadow_enabled)
		elif event.keycode == KEY_H:
			help.visible = not help.visible


func set_low_power(enabled: bool) -> void:
	lighting.set_low_power(enabled)
	var mode := "Low power" if enabled else "Standard"
	help.text = "WASD   Move      Space   Jump      R   Reset      L   Lighting (%s)      H   Hide help" % mode


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	runner.move(direction, Input.is_action_just_pressed(&"jump"), delta)
	_follow()


func _follow() -> void:
	lighting.follow(runner.global_position, 0.0)
	camera.position = Vector3(runner.position.x * 0.37, 2.08, runner.position.z + 4.14)
