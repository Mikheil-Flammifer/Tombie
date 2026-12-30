extends RefCounted

enum State { READY, PLAYING, ESCAPED, TIME_UP }
const LIMIT := 120.0

var state := State.READY
var remaining := LIMIT
var collected := 0
var required: int
var score := 0


func _init(count: int) -> void:
	required = count


func advance(delta: float, moving: bool) -> void:
	if state == State.READY and moving:
		state = State.PLAYING
	if state == State.PLAYING:
		remaining = maxf(0, remaining - delta)
		if remaining <= 0:
			state = State.TIME_UP


func collect() -> void:
	if state == State.PLAYING and collected < required:
		collected += 1
		score += 100


func try_escape() -> void:
	if state == State.PLAYING and collected == required:
		score += 500 + ceili(remaining) * 10
		state = State.ESCAPED


func finished() -> bool:
	return state == State.ESCAPED or state == State.TIME_UP
