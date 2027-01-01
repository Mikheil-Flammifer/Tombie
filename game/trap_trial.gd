extends "res://game/runner_session.gd"

const TimedTrap = preload("res://game/traps/timed_trap.gd")
const Guard = preload("res://game/enemies/skeleton_pursuer.gd")
const TrialLane = preload("res://game/traps/trial_lane.gd")

enum Result { NONE, ESCAPED, CAUGHT, FELL }

@export_range(0.1, 1.5, 0.05, "suffix:s") var stumble_seconds := 0.48
@onready var guard: Guard = $Guard
@onready var spikes: TimedTrap = $Spikes
@onready var arrows: TimedTrap = $WallArrow
@onready var lane: TrialLane = $Lane
@onready var cue: Label = $Cue
@onready var status: Label = $Status
@onready var overhead: Camera3D = $Inset/Map/View/Camera
@onready var result_camera: Camera3D = $ResultCamera

var result := Result.NONE
var _feedback := 0.0


func _ready() -> void:
	spawn = $Spawn
	spikes.hit.connect(_on_hit)
	arrows.hit.connect(_on_hit)
	for pit: Area3D in lane.pits:
		pit.body_entered.connect(_on_fall)
	guard.caught.connect(_on_catch)
	super()


func restart() -> void:
	super()
	result = Result.NONE
	_feedback = 0.0
	guard.stop_chase()
	guard.hide()
	guard.position = Vector3(-1.95, 0, 0)
	rig.camera.make_current()
	$Inset.show()
	spikes.reset()
	arrows.reset()
	# Angle the trial camera down enough to see the floor just ahead.
	rig.apply_mouse_look(Vector2(0, 0.19 / rig.mouse_sensitivity))
	_update_inset()
	cue.text = ""
	status.text = ""
	controls.text = "TRAP RUN\nW  Start      A / D  Steer      Space  Jump      R  Restart"


func _physics_process(delta: float) -> void:
	if result != Result.NONE:
		return
	var was_running := running
	super(delta)
	_update_inset()
	if not running:
		return
	if not was_running:
		var start := Transform3D(Basis(Vector3.UP, SPAWN_YAW), guard.position)
		guard.start_chase(runner, _straight_lane, global_transform * start)
		guard.show()
	spikes.advance(runner, delta)
	arrows.advance(runner, delta)
	for pit: Area3D in lane.pits:
		var to_gap := pit.position.x - guard.position.x
		if to_gap > 1.5 and to_gap <= 1.85:
			guard.jump_gap()
	_feedback = maxf(0.0, _feedback - delta)
	_update_hint()
	if runner.position.x >= TrialLane.FINISH:
		_finish(Result.ESCAPED, "Escaped")


func _straight_lane(_from: Vector3, target: Vector3) -> Vector3:
	return target


func _update_inset() -> void:
	# A live overhead view of the practice lane, below its ceiling.
	overhead.position = Vector3(runner.position.x, 4.85, runner.position.z)
	overhead.basis = Basis(Vector3.UP, runner.rotation.y) * Basis(Vector3.RIGHT, -PI / 2)


func _jump_hint(name: String, distance: float) -> String:
	if not runner.is_on_floor() or distance < 0.0:
		return ""
	if distance <= 2.9 and distance > 1.3:
		return name + "    /    Jump now"
	return name


func _update_hint() -> void:
	var gap := runner.position.distance_to(guard.position)
	status.text = "Pursuer   %.1f m" % gap
	cue.text = ""
	if _feedback > 0:
		cue.text = "Stumbled!"
	elif arrows.phase == TimedTrap.Phase.WARNING:
		cue.text = _jump_hint("Pressure plate", arrows.position.x - runner.position.x)
		if cue.text == "Pressure plate":
			cue.text += "    /    Dodge or jump"
	elif arrows.phase == TimedTrap.Phase.ACTIVE:
		cue.text = "Arrow!"
	elif spikes.phase in [TimedTrap.Phase.WARNING, TimedTrap.Phase.ACTIVE] and runner.position.x < spikes.position.x + 0.5:
		cue.text = _jump_hint("Spikes ahead", spikes.position.x - runner.position.x)
	else:
		for pit: Area3D in lane.pits:
			var distance := pit.position.x - runner.position.x
			if distance >= 0 and distance < 7.0:
				cue.text = _jump_hint("Broken floor", distance)


func _on_hit(body: CharacterBody3D) -> void:
	if body == runner and running:
		runner.stumble(stumble_seconds)
		_feedback = stumble_seconds + 0.2


func _on_fall(body: Node3D) -> void:
	if body == runner and running and runner.position.y < -0.4:
		_finish(Result.FELL, "Fell into the pit")


func _on_catch(body: Node3D) -> void:
	if body == runner and running:
		_finish(Result.CAUGHT, "Caught")


func _finish(outcome: Result, message: String) -> void:
	if result != Result.NONE:
		return
	result = outcome
	running = false
	runner.velocity = Vector3.ZERO
	if outcome != Result.CAUGHT:
		guard.stop_chase()
	if outcome != Result.ESCAPED:
		# Keep the guard out of the foreground and show the lunge or the open pit.
		var focus := runner.position + Vector3.UP * 0.98
		if outcome == Result.CAUGHT:
			focus = (runner.position + guard.position) * 0.5 + Vector3.UP
		var side := 2.25 if focus.z < 0.0 else -2.25
		result_camera.position = Vector3(focus.x - 0.35, 1.55 if outcome == Result.CAUGHT else 2.6, side)
		result_camera.look_at(to_global(focus))
		result_camera.make_current()
	$Inset.hide()
	cue.text = ""
	status.text = ""
	controls.text = message + "\nR  /  Y    Try again"
	controls.show()
