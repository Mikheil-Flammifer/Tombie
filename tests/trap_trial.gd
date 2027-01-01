extends SceneTree

const Trial = preload("res://game/trap_trial.gd")
const SCENE = preload("res://game/trap_trial.tscn")
const Trap = preload("res://game/traps/timed_trap.gd")
var _trial: Trial
var _failed := false
var _spikes := 0
var _arrows := 0
var _presses := 0
var _warning_x := 0.0
var _hit_gap := 0.0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, description: String) -> void:
	if not condition:
		_failed = true
		push_error(description)


func _run() -> void:
	_trial = SCENE.instantiate() as Trial
	root.add_child(_trial)
	_trial.spikes.hit.connect(_spike_hit)
	_trial.spikes.phase_changed.connect(_phase)
	_trial.arrows.hit.connect(_arrow_hit)
	_trial.arrows.connect(&"pressed", _on_press)
	var player := _trial.guard.animation
	_check(player.get_animation(&"Catch").loop_mode == Animation.LOOP_NONE, "Catch plays once")
	_check(player.get_animation(&"Chase").loop_mode == Animation.LOOP_LINEAR, "Chase loops")
	var skeleton := _trial.guard.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_check(skeleton.get_bone_count() == 15, "Both clips use the original skeleton")

	await _play([8.0, 18.0, 30.5, 40.5], Trial.Result.ESCAPED)
	_check(_spikes + _presses + _arrows == 0, "Timed jumps avoid all damage and leave the plate raised")
	_check(_trial.guard.position.x > 40 and _trial.guard.position.y > 0.1, "Pursuer follows over both pits")

	await _play([8.0, 30.5, 40.5], Trial.Result.ESCAPED, 1.92)
	_check(_presses == 0 and _arrows == 0, "Run beside the pressure plate without firing")
	await _play([8.0, 30.5, 40.5], Trial.Result.ESCAPED)
	_check(_spikes == 0 and _presses == 1 and _arrows == 1, "One press fires one horizontal arrow")
	await _play([18.0, 30.5, 40.5], Trial.Result.ESCAPED)
	_check(_spikes == 1 and _arrows == 0, "Recover from one spike hit")
	_check(_hit_gap > 2.0, "Hit occurs before the guard catches up")

	await _play([], Trial.Result.CAUGHT)
	_check(_spikes == 1 and _arrows == 1 and _presses == 1, "Two missed hazards close the lead")
	_check(player.current_animation == &"Catch", "Catch action replaces chase")
	var pose := skeleton.get_bone_global_pose(skeleton.find_bone("Hand.L")).origin
	for i in 20:
		await physics_frame
	var reach := skeleton.get_bone_global_pose(skeleton.find_bone("Hand.L")).origin
	_check(pose.distance_to(reach) > 0.15, "Catch visibly reaches for the runner")
	await _play([8.0, 18.0], Trial.Result.FELL)
	_check(_trial.runner.position.y < -0.5, "Runner falls through the missing floor")
	_check(not _trial.guard.is_physics_processing(), "Fall cancels pursuit")
	var stopped := _trial.runner.position
	for i in 24:
		await physics_frame
	_check(_trial.runner.position == stopped and _trial.result == Trial.Result.FELL, "Result is final")
	await _play([8.0, 18.0, 30.5], Trial.Result.FELL)
	_check(_trial.runner.position.x > 42.0, "Missing the second jump also ends the run")
	await _reset_during_shot()
	if not _failed:
		print("Trap trial checks passed")
	quit(1 if _failed else 0)


func _phase(next: Trap.Phase) -> void:
	if next == Trap.Phase.WARNING:
		_warning_x = _trial.runner.position.x
	elif next == Trap.Phase.ACTIVE:
		var distance := _trial.spikes.position.x - _warning_x
		_check(distance > 5.8 and distance < 6.1, "Spike warning starts a second ahead at 6 m/s")


func _spike_hit(body: CharacterBody3D) -> void:
	_spikes += 1
	_check(body == _trial.runner and _trial.spikes.phase == Trap.Phase.ACTIVE, "Active spikes only")
	_hit_gap = body.position.distance_to(_trial.guard.position)


func _arrow_hit(body: CharacterBody3D) -> void:
	_arrows += 1
	_check(body == _trial.runner and _trial.arrows.phase == Trap.Phase.ACTIVE, "Arrow hits the player")
	_check(absf(body.position.x - 22.25) < 0.5, "Bolt crosses at the wall sockets")


func _on_press() -> void:
	_presses += 1


func _start(offset: float = 0.0) -> void:
	var restart := InputEventAction.new()
	restart.action = &"restart"
	restart.pressed = true
	root.push_input(restart)
	for i in 4:
		await physics_frame
	_check(_trial.result == Trial.Result.NONE and not _trial.running, "Reset clears the result")
	_check(_trial.spikes.phase == Trap.Phase.IDLE and _trial.arrows.phase == Trap.Phase.IDLE, "Reset traps")
	_check(root.get_camera_3d() == _trial.rig.camera, "Return to the runner's camera")
	_spikes = 0
	_arrows = 0
	_presses = 0
	_trial.runner.position.z = offset
	Input.action_press(&"move_forward")
	await physics_frame
	Input.action_release(&"move_forward")


func _play(jumps: Array[float], expected: Trial.Result, offset: float = 0.0) -> void:
	await _start(offset)
	var checked_stumble := false
	for i in 560:
		var x := _trial.runner.position.x
		if not jumps.is_empty() and x >= jumps[0]:
			jumps.pop_front()
			Input.action_press(&"jump")
		await physics_frame
		Input.action_release(&"jump")
		if _trial.result != Trial.Result.NONE:
			break
		if _spikes > 0 and not checked_stumble and x >= 10.5:
			var gap := _trial.runner.position.distance_to(_trial.guard.position)
			_check(gap < _hit_gap - 1.0 and _trial.runner.velocity.x > 0, "Stumble costs ground without braking")
			checked_stumble = true
	_check(_trial.result == expected, "Expected result %d at %s, got %d" % [expected, _trial.runner.position, _trial.result])
	if _spikes > 0:
		_check(checked_stumble, "Measured the stumble before the next trap")


func _reset_during_shot() -> void:
	await _start()
	for i in 340:
		await physics_frame
		if _trial.arrows.phase == Trap.Phase.ACTIVE:
			break
	_check(_trial.arrows.phase == Trap.Phase.ACTIVE, "Mid-flight reset setup")
	_trial.restart()
	for i in 40:
		await physics_frame
	_check(not _trial.arrows.get_node("Visual/Bolt").visible, "No stale projectile")
	_check(_arrows == 0 and not _trial.running and _trial.runner.velocity.is_zero_approx(), "No delayed hit")
