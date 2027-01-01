# Milestone 2 chase handoff

Mikheil supplies the pursuer and visual modules. Konstantine owns the maze, integration and session outcome. This interface follows the layout at `konstantine` commit `ab60294`. The catch signal and tuning are proposals for review.

## Replay the chase

Open [chase_preview.tscn](../tests/chase_preview.tscn) in Godot 4.7.2 and press **F6**. The runner starts 3.5 m ahead, turns the corner, climbs a ramp and hits the end wall. Watch the skeleton close the gap. **R** or the north gamepad button repeats the test. The replay drives both actors automatically. F5 still opens the tomb.

From a fresh checkout, import the project in the editor first. Then run either command from the project root.

```sh
godot --path . res://tests/chase_preview.tscn
godot --headless --path . --fixed-fps 60 --script res://tests/skeleton_pursuit.gd
```

The [Blender asset notes](../art/README.md#modular-tomb-kit) give the module pivots, dimensions and export settings.

## Wiring

Keep the grid adapter alive on the session. Build it after the maze is ready and replace it after each maze rebuild. Assign a world-space transform at floor height, with enough space behind the runner. Start pursuit after the runner has a head start.

```gdscript
const ChaseGrid = preload("res://game/enemies/chase_grid.gd")
var grid: ChaseGrid

func begin_chase(spawn: Transform3D) -> void:
	var layout := maze.active_layout
	grid = ChaseGrid.new(maze, layout.cells, layout.CELL_SIZE, layout.shortest_path)
	pursuer.start_chase(runner, grid.next_waypoint, spawn)
```

- The navigation callable takes two world positions in metres and returns the next world waypoint or `Vector3.INF` if disconnected. Gravity and World collision control elevation. The adapter uses the maze's transform and the layout's unique XZ columns. The higher cell spans the entire ramp, so a jump or slope cannot change floors in the path search.
- Connect `pursuer.caught(target)` once. The pursuer stops before emitting and rearms only on a new `start_chase`. Use `stop_chase()` on exit, restart or terminal results. The session accepts only the first valid outcome for the active runner.
- On `maze.dead_end_entered(cell, body)`, end the run immediately for the active runner, independently of distance. The session also handles `maze.exit_entered(id, body)`. Neither the skeleton nor the art chooses a result.
- Initial tuning is 5.2 m/s against the 6 m/s runner. Catch range is 1.05 m in 3D between foot origins and requires an unobstructed line between torsos. The enemy occupies layer 3, queries World (layer 1) and cannot activate Player triggers.
- The first physics tick allows newly positioned walls to sync. After that the pursuer follows the next cell centre until it enters the runner's cell, then targets the runner directly. A change of destination cell refreshes the route.

## Verification

The [automated replay](../tests/skeleton_pursuit.gd) covers the bend, both ramp directions, a rotated and translated course, blocked sight immediately after moving walls, target changes and deletion, an interrupted run, catch range, a single event per chase and restart.

An isolated compatibility run used the actual layout and greybox from `ab60294`. The skeleton reached a stationary target along all 28 tested routes, going from spawn to each exit and marked dead end and back across the three layouts and their mirrors. This checked navigation only. The session must still distinguish exits, immediate dead-end loss and a catch during a live run.
