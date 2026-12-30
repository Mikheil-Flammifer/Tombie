extends Node2D

const Run = preload("res://game/run.gd")
const Dungeon = preload("res://game/dungeon.gd")
const INK := Color("100e22")
const MINT := Color("63ffda")
const GOLD := Color("ffdb63")
const ROSE := Color("ff4d6d")
const PAPER := Color("fcf5ef")
const LILAC := Color("b9b5dc")
const HERO: Array[String] = [
	".....#######.....",
	"...##ggggggg##...",
	"..#gmmmmmmmmmg#..",
	".#gmmwwmmmmmmmg#.",
	".#gmmm#######mg#.",
	"#gmm##nnnnnnn#m#.",
	"#gmm#nnyynnyyn##.",
	"#gmm#nnyynnyyn##.",
	".#ggm#nnnnnnn#g#.",
	"..#ggm#######g#..",
	"##r#rrrrrrrrr#...",
	"#rrr#ggmmmmgg#...",
	".##.#wgmyymgw#...",
	"....##gggggg##...",
	".....#bb##bb#....",
	".....###..###....",
]
const SKULL: Array[String] = [
	"....#######....",
	"..##wwwwwww##..",
	".#wwwwwwwwwww#.",
	".#wwwwwwwwwww#.",
	"#ww##wwwww##wb#",
	"#w####www####b#",
	"#w#rr#www#rr#b#",
	".#w##ww#ww##b#.",
	"..##wbwbwbw##..",
	"....#######....",
	"..#wb#www#bw#..",
	".#w#.##w##.#w#.",
	".#b#.#www#.#b#.",
	"..#..#####..#..",
	"....#b#.#b#....",
	"...#ww#.#ww#...",
]
const KEY: Array[String] = [
	"..####.......",
	".#yyyy#......",
	"#yw##yy######",
	"#yy##yyyyyyy#",
	".#yyyy##y##y#",
	"..####.##.##.",
]
const HEART: Array[String] = [".rr..rr.", "rwwrrrrr", "rwrrrrrr", "rrrrrrrr", ".rrrrrr.", "..rrrr..", "...rr..."]
const PALETTE: Dictionary[String, Color] = {
	"#": INK, "m": MINT, "g": Color("159e98"), "r": ROSE, "y": GOLD,
	"n": Color("25203c"), "w": PAPER, "b": Color("b4a4bd"),
}

var camera: Camera3D
var run: Run
var t := 0.0


func at(p: Vector2, height: float = 0.0) -> Vector2:
	return camera.unproject_position(Vector3(p.x, height, p.y)).round()


func label(value: String, pos: Vector2, size: int, tint: Color) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var origin := (pos + Vector2(-width * 0.5, size * 0.34)).round()
	draw_string(font, origin, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func sprite(pattern: Array[String], pos: Vector2, scale_px: int, dim: bool = false) -> void:
	var start := (pos - Vector2(pattern[0].length(), pattern.size()) * scale_px / 2).round()
	for y in pattern.size():
		for x in pattern[y].length():
			var pixel: String = pattern[y][x]
			if pixel != ".":
				var color: Color = Color("403857") if dim else PALETTE[pixel]
				draw_rect(Rect2(start + Vector2(x, y) * scale_px, Vector2.ONE * scale_px), color)


func glow(center: Vector2, radius: float, tint: Color) -> void:
	for i in range(1, 9):
		draw_circle(center, radius * i / 8.0, Color(tint, 0.045))


func _draw() -> void:
	t = Time.get_ticks_msec() * 0.001
	for p in Dungeon.BRAZIERS:
		var f := at(Vector2(p), 1.0)
		glow(f, 42, Color.ORANGE)
		var tip := Vector2(sin(t * 6 + p.x) * 3, -18 + 3 * sin(t * 10 + p.y))
		draw_colored_polygon([f + tip, f + Vector2(8, 1), f + Vector2(0, 7), f + Vector2(-8, 1)], Color("ff7732"))
		draw_circle(f, 5, Color("ffe48a"))
	for p in run.gates:
		var index: int = run.gates[p]
		var color: Color = Dungeon.COLORS[index]
		var door := at(Vector2(p), 0.96)
		var tag := door - Vector2(0, 43)
		draw_rect(Rect2(tag - Vector2(66, 14), Vector2(132, 28)), INK)
		label(Run.EXITS[index].to_upper(), tag, 15, color)
		if run.keys.is_empty():
			glow(door, 44, color)
			label("GO", door, 16, color)
		else:
			draw_arc(door - Vector2(0, 4), 5, PI, TAU, 12, color, 3)
			draw_rect(Rect2(door - Vector2(8, 3), Vector2(16, 12)), color)
			draw_circle(door + Vector2(0, 2), 2, INK)
	for p in run.spikes:
		var phase := run.trap_phase(p)
		if phase >= Run.WARNING:
			var danger := phase >= Run.TRAP_UP
			draw_rect(Rect2(at(Vector2(p)) - Vector2(19, 15), Vector2(38, 30)), ROSE if danger else GOLD, false, 2.0)
			if not danger:
				label("!", at(Vector2(p)), 22, GOLD)
	for p in run.keys:
		var pos := at(Vector2(p)) - Vector2(0, 9 + sin(t * 3 + p.x) * 3)
		glow(pos, 37, GOLD)
		sprite(KEY, pos, 3)
		label("+", pos + Vector2(12, -16), 16, PAPER)
	for enemy in run.enemies:
		actor(enemy, false)
	actor(run.player, true)
	status()
	if run.state > Run.State.PLAYING:
		result()


func actor(walker: Run.Walker, hero: bool) -> void:
	var pos := at(walker.position()) + Vector2(0, 8)
	var tint := MINT if hero else ROSE
	var bounce := sin(t * 4) * 1.5
	if walker.target != walker.cell and run.state == Run.State.PLAYING:
		bounce = -abs(sin(walker.progress * PI)) * 5.0
	draw_set_transform(pos, 0.0, Vector2(1, 0.4))
	draw_circle(Vector2.ZERO, 19, Color("090316bc"))
	draw_set_transform(Vector2.ZERO)
	pos.y -= 20 - bounce
	glow(pos, 35, tint)
	if hero and run.shield > 0:
		draw_circle(pos, 27, MINT, false, 2.0)
	sprite(HERO if hero else SKULL, pos, 3)
	if hero and run.state == Run.State.READY:
		label("YOU", pos - Vector2(0, 48), 17, MINT)
		draw_colored_polygon([pos + Vector2(-6,-37), pos + Vector2(6,-37), pos + Vector2(0,-30)], MINT)


func status() -> void:
	label("T O M B I E", Vector2(164, 40), 32, MINT)
	for i in Run.MAX_HEARTS:
		sprite(HEART, Vector2(360 + i * 40, 41), 4, i >= run.hearts)
	var seconds := ceili(run.remaining)
	label("%02d:%02d" % [seconds / 60, seconds % 60], Vector2(640, 39), 40, ROSE if seconds <= 15 else PAPER)
	sprite(KEY, Vector2(809, 40), 3)
	label("%d / 3" % (3 - run.keys.size()), Vector2(877, 39), 28, GOLD)
	label("SCORE", Vector2(1040, 41), 16, LILAC)
	label("%05d" % run.score, Vector2(1148, 39), 30, PAPER)
	draw_line(Vector2(74, 75), Vector2(1206, 75), Color("2d274b"), 2)
	var hint := "Collect 3 keys, then escape through any gate."
	if run.keys.is_empty():
		hint = "All gates open! Pick your exit."
	if run.message_time > 0:
		hint = run.message
	label("WASD  /  Arrows   ·   Move", Vector2(211, 762), 19, LILAC)
	label(hint, Vector2(640, 761), 21, MINT)
	label("R   ·   Restart", Vector2(1128, 762), 19, LILAC)


func result() -> void:
	draw_rect(Rect2(0, 0, 1280, 800), Color("070419b0"))
	draw_rect(Rect2(395, 265, 490, 270), INK)
	var won := run.state == Run.State.ESCAPED
	var tint := MINT if won else ROSE
	draw_rect(Rect2(395, 265, 490, 4), tint)
	var title := "Caught!" if run.state == Run.State.CAUGHT else "Time’s up!"
	label("Maze cleared!" if won else title, Vector2(640, 324), 42, tint)
	var subtitle: String = "Exit to " + Run.EXITS[run.route] if won else "Stay clear of skeletons and raised spikes."
	label(subtitle, Vector2(640, 380), 20, PAPER)
	label("Score   %d" % run.score, Vector2(640, 430), 27, GOLD)
	label("Press Enter to play again", Vector2(640, 493), 18, LILAC)
