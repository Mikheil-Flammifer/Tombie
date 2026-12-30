# How AI helped test Tombie’s three exits

I started with a booth game idea in JetBrains Rider. A runner gets two minutes to escape a maze while skeletons give chase. The player should be able to choose one of three exits, even on a first visit.

I used Codex through JetBrains Air in Rider to implement the first maze in GDScript, then asked for an overhead view of the 3D dungeon. Keeping the [game rules](game/run.gd) separate from the [3D dungeon](game/dungeon.gd) let the same movement and damage code run in Godot without a window.

## A choice the maze took away

The agent wrote a [playtest](tests/check.gd) that tries all six key orders for each of three gates. It walks shortest paths while the skeletons and spikes remain active. An early run flagged a mismatch between the intended gate and the one the player actually entered. An unlocked gate on a through path could end a run early.

Moving the gates into separate alcoves made the choice deliberate. On the new layout, the simulated runner reached its intended gate in 17 of 18 attempts. Every exit had a winning route. A separate rendered check sent a right-arrow input, then pressed R and verified that the starting position and two-minute timer returned.

I could repeat all eighteen routes after a layout change with one command. When we ran the checks again before starting work on the chase camera, we [recorded the results for each gate](docs/ROADMAP.md#functional-checks). That leaves a different question for live playtesting at the booth. Can a new player spot the keys and understand the spike warning without help?
