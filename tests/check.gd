extends SceneTree

const Run = preload("res://game/run.gd")
const ORDERS = [[0,1,2], [0,2,1], [1,0,2], [1,2,0], [2,0,1], [2,1,0]]
var failed := false


func check(condition: bool, description: String) -> void:
	if not condition:
		push_error(description)
		failed = true


func _initialize() -> void:
	for route in range(1, 4):
		var wins := 0
		for order: Array in ORDERS:
			var run := Run.new()
			if traverse(run, order, route):
				check(run.route == route and run.score > 800, "Exit and score")
				wins += 1
		print("Exit %d: %d / 6 key orders reached this gate" % [route, wins])
		check(wins > 0, "No winning path to exit %d" % route)
	var game := Run.new()
	game.tick(5.0, Vector2i.ZERO)
	check(game.remaining == 120 and game.state == Run.State.READY, "Idle lobby")
	game.tick(0.01, Vector2i.DOWN)
	check(game.player.target == game.player.cell, "Wall collision")
	game.remaining = 0.01
	game.tick(0.02, Vector2i.ZERO)
	check(game.state == Run.State.TIME_UP and game.remaining == 0, "Timeout")
	game = Run.new()
	for i in 1800:
		game.tick(1.0 / 60, Vector2i.DOWN)
	check(game.state == Run.State.CAUGHT, "Skeleton pursuit")
	if not failed:
		print("Tombie checks passed")
	quit(1 if failed else 0)


# Follow shortest paths, leaving normal movement, enemies and traps enabled.
func traverse(run: Run, order: Array, gate: int) -> bool:
	var targets: Array[Vector2i] = []
	for index: int in order:
		targets.append(run.keys[index])
	targets.append(run.gates.find_key(gate))
	for goal in targets:
		var path: Array[Vector2i] = []
		var p: Vector2i = goal
		if not run._distances.has(p):
			return false
		while p != run.player.cell:
			var prev := p
			for d in Run.DIRECTIONS:
				if run._distances.get(p + d, 999) < run._distances[p]:
					p += d
					break
			if prev == p:
				return false
			path.push_front(prev - p)
		for direction in path:
			var start: Vector2i = run.player.cell
			for frame in 20:
				run.tick(1.0 / 60, direction)
				if run.state == Run.State.ESCAPED:
					return true
				if run.state != Run.State.PLAYING:
					return false
				if run.player.cell != start:
					break
			if run.player.cell == start:
				return false
	return false
