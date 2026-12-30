# Movement playground

Open [movement_playground.tscn](../game/movement_playground.tscn) in Godot and press **F6**, or run `godot --path . res://game/movement_playground.tscn`. **F5** still runs the original tomb. The [level scene](../game/levels/movement_test.tscn) builds the test geometry at runtime. Run the composition to get the character and camera.

## Try the route

1. Tap **W** or push the left stick forward. Release to keep running at 6 m/s. Turn right with **D** or the left stick just before the first corner. The corridors are 5 m wide.
2. Take the left branch at the T-junction into the open area. Mouse, IJKL and right stick turn the view. For this trial, horizontal look also steers the run. Looking alone while idle keeps the runner at the start.
3. Turn left toward the 0.6 m block. Jump with **Space** or the south button about 2 m before its centre. Swing right twice to approach the 0.8 m block from the opposite direction. Jump it and continue through the 2 m gap.
4. Press **R** or the north button, including mid-jump. Check that the runner returns to the marker and the camera faces down the first corridor. Release held controls before starting again. **Esc** releases the mouse and a click recaptures it.

## Integration

[MovementPlayground](../game/movement_playground.gd) places [runner_body](../game/player/runner_body.tscn) at `MovementTest/Spawn` with local yaw `-PI / 2` to face +X. The [camera rig](../game/camera/README.md) targets the runner. Its single current camera aims 1.42 m above the feet here to frame the whole character when the spawn wall shortens the arm. The tomb continues to use its own camera.

The parent forwards mouse deltas once per captured event and combines steer and stick look once per physics tick. It passes the rig's smoothed world yaw to [Runner.move](TECHNICAL_DESIGN.md#using-the-runner-in-the-movement-course). Restart resets movement and view together.

## Milestone 1 checks

The [geometry test](../tests/movement_playground.gd), [camera test](../tests/camera_collision.gd) and [integrated run](../tests/playground_integration.gd) are in the [automated suite](../README.md#automated-checks). To repeat the rendered run, use the command below. It saves frames under `builds/milestone-one/` and filters live mouse movement during the scripted route.

```sh
godot --path . --fixed-fps 60 --script res://tests/playground_integration.gd -- --capture
```

At 60 physics ticks/s the scripted route missed zero turns. Both jumps peaked at 1.26 m and travelled 4.10 m from takeoff to landing. The arm shortened at spawn and recovered in the corridor. No sampled frame on the route showed a wall crossing the line from the runner's torso to the camera or the torso outside the view. Rendered frame review caught a control hint covering the boots at spawn. The hint now sits above the runner.

**Pending joint playtest.** Both developers should try late turns, steering against walls and restart with keyboard/mouse and a physical controller. Record missed turns, blocked views and jump timing here. The controller checks currently use synthetic events. Konstantine should review corner visibility and whether horizontal look should steer.
