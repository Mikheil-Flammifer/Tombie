extends SceneTree

const Main = preload("res://game/main.gd")
const Run = preload("res://game/run.gd")
const TRIGGER = preload("res://game/interactables/player_trigger.tscn")
const STEP := 1.0 / 60.0

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_settings()
	_check_maze()
	await _check_trigger()
	if not _failed:
		print("Tombie foundation checks passed")
	quit(1 if _failed else 0)


func _check(condition: bool, description: String) -> void:
	if not condition:
		push_error(description)
		_failed = true


func _key(code: Key, pressed: bool = true) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	return event


func _check_settings() -> void:
	var bindings: Dictionary[Key, StringName] = {
		KEY_W: &"move_forward", KEY_UP: &"move_forward",
		KEY_S: &"move_back", KEY_DOWN: &"move_back",
		KEY_A: &"move_left", KEY_LEFT: &"move_left",
		KEY_D: &"move_right", KEY_RIGHT: &"move_right",
		KEY_SPACE: &"jump", KEY_R: &"restart", KEY_ENTER: &"play_again",
		KEY_I: &"look_up", KEY_K: &"look_down", KEY_J: &"look_left", KEY_L: &"look_right",
	}
	for code in bindings:
		var action := bindings[code]
		_check(InputMap.has_action(action) and _key(code).is_action(action),
				"Expected %s to trigger %s" % [OS.get_keycode_string(code), action])

	var layers: Array[String] = ["World", "Player", "Enemies", "Triggers", "Projectiles"]
	for i in layers.size():
		var path := "layer_names/3d_physics/layer_%d" % (i + 1)
		_check(ProjectSettings.get_setting(path) == layers[i], "Expected %s at %s" % [layers[i], path])


func _check_maze() -> void:
	var scene: PackedScene = preload("res://game/main.tscn")
	var game := scene.instantiate() as Main
	_check(game != null, "The overhead maze must still load")
	if game == null:
		return
	root.add_child(game)
	game.set_physics_process(false)
	_check(game.hud.run == game.run and game.hud.camera == game.dungeon.camera, "HUD wiring")
	var spawn := game.run.player.cell
	root.push_input(_key(KEY_SPACE))
	root.push_input(_key(KEY_SPACE, false))
	game._physics_process(STEP)
	_check(game.run.state == Run.State.READY, "Reserved jump action leaves maze idle")

	root.push_input(_key(KEY_D))
	root.push_input(_key(KEY_LEFT))
	game._physics_process(STEP)
	_check(game.run.player.target == spawn + Vector2i.LEFT, "Newest key takes priority")
	root.push_input(_key(KEY_LEFT, false))
	root.push_input(_key(KEY_ENTER))
	_check(game.run.state == Run.State.PLAYING, "Enter cannot restart a live run")
	root.push_input(_key(KEY_ENTER, false))
	root.push_input(_key(KEY_R))
	root.push_input(_key(KEY_R, false))
	game._physics_process(STEP)
	_check(game.run.state == Run.State.READY and game.run.remaining == Run.LIMIT,
			"Restart clears held movement and restores the clock")
	root.push_input(_key(KEY_D, false))

	root.push_input(_key(KEY_D))
	root.push_input(_key(KEY_RIGHT))
	root.push_input(_key(KEY_D, false))
	for i in 14:
		game._physics_process(STEP)
	_check(game.run.player.cell == spawn + Vector2i.RIGHT, "Releasing D leaves Right held")
	game.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	for i in 20:
		game._physics_process(STEP)
	_check(game.run.player.cell == spawn + Vector2i.RIGHT, "Focus loss clears movement")
	root.push_input(_key(KEY_RIGHT, false))

	game.run.remaining = STEP
	game._physics_process(STEP)
	_check(game.run.state == Run.State.TIME_UP, "Timeout reaches results")
	root.push_input(_key(KEY_ENTER))
	root.push_input(_key(KEY_ENTER, false))
	_check(game.run.state == Run.State.READY and game.hud.run == game.run, "Enter starts a fresh run")
	InputMap.action_add_event(&"move_right", _key(KEY_F))
	root.push_input(_key(KEY_F))
	game._physics_process(STEP)
	_check(game.run.player.target == spawn + Vector2i.RIGHT, "Maze honors an added input binding")
	root.push_input(_key(KEY_F, false))
	InputMap.action_erase_event(&"move_right", _key(KEY_F))
	game.free()


func _body(layer: int) -> CharacterBody3D:
	var body := CharacterBody3D.new()
	body.collision_layer = 0
	body.set_collision_layer_value(layer, true)
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	body.add_child(collider)
	root.add_child(body)
	return body


func _check_trigger() -> void:
	var trigger := TRIGGER.instantiate() as Area3D
	root.add_child(trigger)
	_check(trigger.collision_layer == 8 and trigger.collision_mask == 2, "Player trigger filters")
	var other := TRIGGER.instantiate() as Area3D
	_check(trigger.get_node("CollisionShape3D").shape != other.get_node("CollisionShape3D").shape,
			"Independent trigger shapes")
	other.free()
	var player := _body(2)
	var enemy := _body(3)
	player.position.x = -2.0
	await physics_frame
	_check(player.move_and_collide(Vector3.RIGHT * 2.0) == null, "Trigger permits entry")
	await physics_frame
	await physics_frame
	_check(trigger.overlaps_body(player), "Trigger detects the player")
	_check(not trigger.overlaps_body(enemy), "Trigger ignores enemies")
	player.free()
	enemy.free()
	trigger.free()
