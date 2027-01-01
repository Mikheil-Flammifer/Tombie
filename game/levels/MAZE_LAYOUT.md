# Maze environment handoff

This is Konstantine's standalone greybox, not the finished two-stage game. It supplies a shared layout, collidable geometry, exit/dead-end events and a nearby minimap without taking ownership of Mikheil's runner or session rules. The shapes, signs, dimensions and proposed interfaces are starting points for a joint playtest.

## Try the preview

From the project root, run `godot --path . res://game/levels/maze_preview.tscn`, or open that scene in the Godot editor and press F6. The preview uses the existing runner and its original camera, not the new separate camera rig. W starts, A/D steers, Space jumps, R resets, 1/2/3 select layouts and V toggles the mirror variant. Click to capture the mouse; Escape releases it. Exit and dead-end events end this preview only; it does not transition stages, chase the player, score, or implement final rules.

The first layout has two exits (`east`, `upper`), one dead end and a ramp. Two different flat example layouts (`second_maze_east.tres`, `second_maze_upper.tres`) each have a final exit. The final mapping from first-stage IDs to destination layouts belongs to the session controller. Do not expose that mapping in player-facing UI.

## Layout contract

`maze_layout.gd` extends `Resource`. Cells are `Vector3i(x, height, z)` with 5 m horizontal spacing and 1.5 m between levels. `cell_position(cell)` returns local world coordinates. `spawn` and `spawn_yaw` (world radians for an unrotated maze), `exits` (opaque IDs to cells) and `dead_ends` describe the layout. `neighbors(cell)`, `reachable_from(start)` and `shortest_path(start, destination)` expose graph data for navigation; a path is a sequence of cells, not a steering implementation. The scene's transform must be applied when interpreting local positions in world space.

Cells connect if their horizontal Manhattan distance is one and their height differs by at most one. All such cells are connected; this version does not support doors, one-way links or vertically stacked cells in one horizontal column. A ramp occupies the higher cell and must connect straight to one lower and one level neighbor. The greybox generates the ramp automatically. These constraints are validated; more complex ramps or stacked floors require an agreed extension to both data and geometry.

`validate()` checks duplicate or overlapping cells, spawn, reachability, the layout's `minimum_exits`, distinct exit cells and IDs, dead-end markers and ramp topology. Empty output only confirms data consistency; collision, camera visibility, fairness, chase pathfinding and timing require separate testing. `variant(seed)` returns a deep copy: even seeds preserve the layout and odd seeds mirror it across X. It preserves exit IDs and does not modify the source. This is a deliberately modest two-variant implementation, not a general random maze generator.

## Scene and event contract

`maze_greybox.tscn` accepts a layout and variant seed. After `_ready()`, `active_layout`, `spawn_position` (local) and `spawn_yaw` are available. `build(layout, seed)` replaces its generated children; call it only when it is safe to reset actors. It emits `exit_entered(id, body)` and `dead_end_entered(cell, body)` for bodies on the Player collision layer. The session controller must identify the correct runner, decide whether the event is valid, prevent duplicate outcomes, apply dead-end defeat, and select/load destinations. The greybox never takes those decisions.

Floors, walls and ramps use the World layer. Turquoise exit and orange dead-end signs are simple temporary cues; test their readability and timing before considering them fair. Level geometry and trigger sizes are greybox values, not final art. Blender modules should replace visuals only after scale, origin, collision and alignment are agreed and tested.

Each cell has a `TrapAnchor_x_y_z` marker at its floor center. The marker is a placement hint, not an automatically spawned trap or proof that a trap is safe there; coordinate its orientation, clearances and timing with Mikheil. On ramp cells the marker is placed halfway between levels.

`nearby_minimap.tscn` takes explicit `maze` and `target` references. It draws a north-up, player-centered view clipped to a small panel and filters cells by nearby horizontal distance; `+` and `-` indicate cells above and below the runner. It does not draw exit IDs or second-stage destinations. Layout geometry and elevation may be visible nearby, so both developers should playtest this provisional map design and decide whether a rotating map is preferable.

## Checks and remaining integration

Run these from the project root:

```sh
godot --headless --path . --script res://tests/maze_layout.gd
godot --headless --path . --fixed-fps 60 --script res://tests/maze_greybox.gd
godot --headless --path . --fixed-fps 60 --script res://tests/maze_traversal.gd
godot --headless --path . --fixed-fps 60 --script res://tests/camera_collision.gd
```

Tests check layout reachability and deterministic variants, wall/floor/ramp collision, a physics capsule crossing every graph connection in both directions across the six stage/variant combinations, event delivery, local minimap filtering, and camera wall collision. They do not test complete routes with the real runner, every camera angle, actual player-facing readability, controller hardware or the final gameplay loop. Coordinate with Mikheil on his camera interface, skeleton navigation, actual stage transitions, asset dimensions and trigger contracts before treating this environment as integrated. The current sample layouts are short for rapid testing; run-length tuning and more complex variation remain to be measured in the real chase.

An isolated combination of `konstantine` commit `d14a91e` and `mikheil` commit `c4bd6fe` passed the maze layout, greybox, player movement and integrated playground checks. This is a compatibility check, not a branch merge or a joint visual playtest; those branches may change.
