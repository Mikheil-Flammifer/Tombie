extends RefCounted

const EXITS: Array[String] = ["", "Moss Garden", "Frost Vault", "Ember Pit"]
# P = player, S = skeleton, ^ = spikes, K = key, 1-3 = exits.
const MAP: Array[String] = [
	"#########################",
	"#1#..^....#.#2#.....#.#3#",
	"#.#.###.#.#.#.###.#.#.#.#",
	"#...#...#........^#.....#",
	"#.#.#.#.#####.#.#####.#.#",
	"#.#..S#.#..K#......S#^..#",
	"#.#.###.#.#.#.###.#.###.#",
	"#.#.....#...#.....#.....#",
	"#.#######.#.#######.###.#",
	"#...#..^#.#.#...^.......#",
	"#.#.#.#.#.#.#.#########.#",
	"#.#.#.#...#...#.........#",
	"#.#.#.###.#####^#####.#.#",
	"#K..#...#.......#......K#",
	"#.#####.#.###.###.#####.#",
	"#......^#....P..........#",
	"#########################",
]
const TRAP_UP := 2.85
const WARNING := 2.2
const LIMIT := 120.0
const MAX_HEARTS := 4
const SPEED := 4.6
const DIRECTIONS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
enum State { READY, PLAYING, ESCAPED, CAUGHT, TIME_UP }

class Walker:
	var cell: Vector2i
	var target: Vector2i
	var progress := 0.0

	func _init(start: Vector2i) -> void:
		cell = start
		target = start

	func position() -> Vector2:
		return Vector2(cell).lerp(target, progress)

	func move(distance: float) -> bool:
		if target == cell:
			return false
		progress += distance
		if progress < 1.0:
			return false
		cell = target
		progress -= 1.0
		return true


var state := State.READY
var remaining := LIMIT
var hearts := MAX_HEARTS
var score := 0
var route := 0
var player: Walker
var enemies: Array[Walker] = []
var keys: Array[Vector2i] = []
var spikes: Array[Vector2i] = []
var gates: Dictionary[Vector2i, int] = {}
var shield := 0.0
var stage_time := 0.0
var message := ""
var message_time := 0.0
var _turn := Vector2i.ZERO
var _turn_time := 0.0
var _distances: Dictionary[Vector2i, int] = {}


func _init() -> void:
	for y in MAP.size():
		for x in MAP[y].length():
			var p := Vector2i(x, y)
			var symbol: String = MAP[y][x]
			match symbol:
				"P": player = Walker.new(p)
				"S": enemies.append(Walker.new(p))
				"K": keys.append(p)
				"^": spikes.append(p)
				"1", "2", "3": gates[p] = int(symbol)
	_update_distances()


func floor_at(p: Vector2i) -> bool:
	return p.y >= 0 and p.y < MAP.size() and p.x >= 0 and p.x < MAP[p.y].length() and MAP[p.y][p.x] != "#"


# A single flood fill gives every pursuer a path around walls.
func _update_distances() -> void:
	var queue: Array[Vector2i] = [player.cell]
	_distances = {player.cell: 0}
	var index := 0
	while index < queue.size():
		var p: Vector2i = queue[index]
		index += 1
		for d in DIRECTIONS:
			var q: Vector2i = p + d
			if floor_at(q) and not _distances.has(q):
				_distances[q] = _distances[p] + 1
				queue.append(q)


func trap_phase(p: Vector2i) -> float:
	return fmod(stage_time + p.x * 0.51 + p.y * 0.77, 3.6)


func _notice(text: String) -> void:
	message = text
	message_time = 1.3


func _arrive() -> void:
	var p := player.cell
	if keys.has(p):
		keys.erase(p)
		score += 100
		shield = maxf(shield, 2.5)
		_notice("GATES OPEN" if keys.is_empty() else "+100   KEY")
	if gates.has(p):
		if not keys.is_empty():
			_notice("FIND ALL KEYS")
		else:
			route = gates[p]
			state = State.ESCAPED
			score += 500 + ceili(remaining) * 10 + hearts * 100
			return
	_update_distances()


func _move_player(direction: Vector2i, delta: float) -> void:
	_turn_time -= delta
	if direction != Vector2i.ZERO and direction != player.target - player.cell:
		_turn = direction
		_turn_time = 0.16
	if player.target == player.cell:
		var desired := _turn if _turn_time > 0 and floor_at(player.cell + _turn) else direction
		_turn_time = 0.0
		if desired == Vector2i.ZERO or not floor_at(player.cell + desired):
			player.progress = 0.0
			return
		player.target += desired
	if player.move(SPEED * delta):
		_arrive()


func _chase(delta: float) -> void:
	var speed := 1.65
	for i in enemies.size():
		var enemy := enemies[i]
		if enemy.cell == enemy.target:
			var best: int = _distances[enemy.cell]
			for j in 4:
				var q: Vector2i = enemy.cell + DIRECTIONS[(j + i) % 4]
				if _distances.get(q, 999) < best:
					best = _distances[q]
					enemy.target = q
		enemy.move(delta * speed)
		if player.position().distance_to(enemy.position()) < 0.68:
			_hurt()


func _hurt() -> void:
	if shield > 0.0:
		return
	hearts -= 1
	shield = 3.0
	_notice("OUCH!   -1 HP")
	if hearts == 0:
		state = State.CAUGHT


func tick(delta: float, direction: Vector2i) -> void:
	if state == State.READY and direction != Vector2i.ZERO:
		state = State.PLAYING
	if state != State.PLAYING:
		return
	remaining = maxf(0, remaining - delta)
	if remaining <= 0.00001:
		remaining = 0.0
		state = State.TIME_UP
		return
	stage_time += delta
	message_time -= delta
	shield = maxf(0, shield - delta)
	_move_player(direction, delta)
	if state != State.PLAYING:
		return
	var foot := Vector2i(player.position().round())
	if foot in spikes and trap_phase(foot) >= TRAP_UP:
		_hurt()
	if stage_time > 1.5:
		_chase(delta)
