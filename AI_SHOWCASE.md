# How AI helped test two views of Tombie

I started with a booth game idea in JetBrains Rider. A runner gets two minutes to escape a maze while skeletons give chase. The player should be able to choose one of three exits, even on a first visit.

I used Codex through JetBrains Air in Rider to implement the first maze in GDScript, then asked for an overhead view of the 3D dungeon. Keeping the [game rules](game/run.gd) separate from the [3D dungeon](game/dungeon.gd) let the same movement and damage code run in Godot without a window.

## A choice the maze took away

The agent wrote a [playtest](tests/check.gd) that tries all six key orders for each of three gates. It walks shortest paths while the skeletons and spikes remain active. An early run flagged a mismatch between the intended gate and the one the player actually entered. An unlocked gate on a through path could end a run early.

Moving the gates into separate alcoves made the choice deliberate. On the new layout, the simulated runner reached its intended gate in 17 of 18 attempts. Every exit had a winning route. A separate rendered check sent a right-arrow input, then pressed R and verified that the starting position and two-minute timer returned.

I could repeat all eighteen routes after a layout change with one command. When we ran the checks again before starting work on the chase camera, we [recorded the results for each gate](docs/ROADMAP.md#functional-checks).

## Following the runner into the tomb

I wanted the player to see a human adventurer running between stone walls. With Codex through JetBrains Air, we added an articulated runner and a collision-aware camera. A first rendered pass showed a washed-out floor and torches hanging in midair. We adjusted sunlight and gave the courtyard torches stone pedestals.

The original grid tests still passed when the new typing rules exposed a compilation error in the HUD. The tests never loaded it. We added [scene checks](tests/foundation.gd) and a [third-person route test](tests/tomb.gd) that moves through both branches using camera-relative controls. A local run collected all three relics and reached the exit with 90.55 seconds left. That gives us a repeatable route for testing geometry changes. We still need first-time players to tell us whether the landmarks are clear.

## Testing a runner who cannot stop

Our team chose continuous running. When Codex added momentum, the old route test missed a turn because it snapped the character to a new heading at each waypoint. We changed the test to steer before corners and loop through the outer corridors. With a single forward press and steering inputs, it collected all three relics and escaped in 38.57 seconds. The new route is longer, so the two times measure different paths. A separate [jump test](tests/player_movement.gd) gave our level designer a repeatable 4.10 m running jump to work with.

## Checking the camera together

When we connected Konstantine’s camera to the runner, Codex helped us turn the [playground route](tests/playground_integration.gd) into a repeatable test in JetBrains Air. The first run passed without a window, then missed a turn when the desktop mouse moved during capture. We filtered live mouse motion in the test and sent a known mouse movement to check steering. With one command we could replay both jumps and inspect the same corners after each change. The captured frames also showed the controls covering the runner’s boots at the start, so we moved the hint above the character.

## Why the jackal turned white

Mikheil wanted a warmer Egyptian fantasy tomb and asked to review the props before placing them in the maze. We used Codex in JetBrains Air to script seven models in Blender and build a [Godot gallery](art/README.md#tomb-props). In the first render, the dark jackal and pale bones both came out white. Codex compared the exported colour data with Godot’s imported materials. The colours were still there, but the stone material ignored them. One shared material restored the paint across the set. A [test](tests/tomb_props.gd) now checks every painted surface after import.
