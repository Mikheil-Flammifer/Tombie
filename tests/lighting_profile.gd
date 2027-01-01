extends SceneTree

## Run with a visible window, --disable-vsync and --fixed-fps 60.
## Use the wall clock for timing. The fixed step keeps the route identical.
const Preview = preload("res://tests/lighting_preview.tscn")
const LightingPreview = preload("res://tests/lighting_preview.gd")


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("This profile needs a rendered window")
		quit(1)
		return
	_profile.call_deferred()


func _profile() -> void:
	var preview := Preview.instantiate() as LightingPreview
	root.add_child(preview)
	preview.help.hide()
	print(RenderingServer.get_video_adapter_name(), " ", root.get_visible_rect().size)
	for run in 6:
		var low := run % 2 == 1
		preview.set_low_power(low)
		await _traverse(preview, false)
		await _traverse(preview, true)
	quit()


func _traverse(preview: LightingPreview, measure: bool) -> void:
	preview.restart()
	Input.action_press(&"move_forward")
	var frames: Array[float] = []
	var peak_draws := 0.0
	var elapsed := 0.0
	var previous := Time.get_ticks_usec()
	for tick in 207:
		if tick == 51 or tick == 120:
			Input.action_press(&"jump")
		if tick == 55 or tick == 127:
			Input.action_release(&"jump")
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if measure and tick >= 7:
			var ms := (now - previous) * 0.001
			frames.append(ms)
			elapsed += ms
			var draws := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			peak_draws = maxf(peak_draws, draws)
		previous = now
	Input.action_release(&"move_forward")
	if measure:
		frames.sort()
		var mode := "Standard" if preview.lighting.key.shadow_enabled else "Low power"
		print("%s   mean %.2f ms   p95 %.2f ms   peak %d draws   final Z %.2f" % [
			mode, elapsed / frames.size(), frames[ceili(frames.size() * 0.95) - 1],
			int(peak_draws), preview.runner.position.z])
