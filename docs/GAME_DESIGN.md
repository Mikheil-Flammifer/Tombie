# Tombie · Third-person game design

> This is an earlier design and contains superseded proposals. The current agreed concept is in [GAME_IDEA.md](GAME_IDEA.md), including automatic running, immediate defeat at dead ends, nearby-only mapping and two branching rounds.

The [playable 3D maze](../README.md) includes a third-person runner, three relics and one exit. Skeletons, traps and a second stage are planned for this view. See the [roadmap](ROADMAP.md#third-person-build-order) for the full design.

## The escape

The camera follows a runner into the Forgotten Tomb. Skeletons rattle down the corridor behind them. A stone sinks underfoot, small openings appear in the wall and a volley of arrows cuts across the passage. Keeping up speed might let the runner escape and draw a skeleton into the volley.

At the next junction, a minimap shows several ways out. Each gate leads to a different second location. One 120-second clock covers the entire run. The game rewards quick decisions, navigation and timing. Start without combat.

Use full 3D for the runner, corridors, jumps, arrows and falls. A perspective camera behind the runner makes distance and overhead clearance important. The minimap gives players the overhead view they need to plan a route.

## v0.2 playtest

Start at the torchlit corridor in the default scene. Turn at the first relic, test both branches and double back. Compare these measurements with the starting estimates below.

### Controls to try

| Input | Action |
| --- | --- |
| W / S | Run forward or back relative to the camera |
| A / D | Move left or right |
| Mouse or IJKL | Rotate the camera |
| Space | Jump |
| R | Restart the test |

Run by default. Turn the character toward movement and keep diagonal and straight running speeds consistent. Compare mouse steering with a keyboard-only version that assists turns.

### Starting measurements

| Parameter | First value to test |
| --- | --- |
| Runner height and collision radius | 1.8 m and 0.4 m |
| Running speed | 6 m/s |
| Jump height | 1.2 m |
| Corridor width and height | 4–5 m wide, 5–7 m tall |
| Standard floor module | 4 × 4 m |
| Camera position in open space | 4.5 m behind the runner, 2.6 m above the floor |
| Downward angle and field of view | 12–18° downward, 75° field of view |

These are tuning estimates. Measure jump distance at running speed before choosing pit widths.

### Camera and movement checks

Use a `CharacterBody3D` with a collision shape and a separate visual model. Mount a `Camera3D` on a `SpringArm3D` under a camera pivot. Let the arm shorten near walls and extend smoothly when space clears. Test automatic alignment after turns without fighting manual mouse input.

- [ ] Run the corridor, turn both ways at the junction and double back without getting stuck.
- [ ] Hug the inside wall at the bend. Check that the camera stays outside the wall and the runner remains visible.
- [ ] Jump at speed and keep the landing area in view.
- [ ] Stop, change direction and restart. Confirm that the camera and movement reset together.
- [ ] Watch a new player try both control schemes. Record missed turns and moments when they lose sight of the path.

## Tomb art and construction

Aim for a stylized adventure atmosphere. Warm braziers illuminate carved sandstone, broken pillars and arched doorways. Cool shadows separate distant passages from the foreground. Use dust, chains, roots, bones and sarcophagi to give intersections recognizable landmarks. Keep floor seams and trap warnings readable in motion.

| Use | Palette starting point |
| --- | --- |
| Deep shadows | `#101521` |
| Stone and highlights | `#756858` and `#B39A78` |
| Torchlight | `#FF963D` |
| Magic and player marker | `#30E7DD` |
| Danger | `#E94B43` |
| Bone | `#D9C9A3` |
| Treasure | `#FFD166` |

Finish one representative corridor before producing the rest of the environment. Build reusable straight passages, corners, junctions, chambers, bridges, trap corridors, entrances and gates. Assemble the first maze by hand. Keep module connections, walkable areas and exit IDs in shared layout data.

## Traps

Give each trap a reusable scene with a trigger, a visible warning, an active phase and a reset. Sound should reinforce warnings that players can already see.

### Pressure plate and wall arrows

1. A footstep depresses an uneven stone. The launcher openings move and a click sounds.
2. After an initial 0.6-second delay, fire 3–5 arrows across the corridor at a proposed 18 m/s.
3. Start with one heart of damage per hit and a four-second reset. Prevent a single volley from draining all health instantly.
4. Test the launcher position against actual running speed. At 6 m/s the runner covers 3.6 m during the warning. Adjust the plate and arrow positions so a player who keeps moving can clear the volley.
5. Try letting arrows stun pursuers. Verify that a player can deliberately lure a skeleton into the trap.

### Opening floor

A floor section shakes, sheds dust and swings open. Give the player enough warning to jump or change direction. A fall costs health and returns the runner to the last safe floor. Keep the clock running. Check that the recovery point is clear of the pit and gives the player time to move before the next attack.

## Skeleton pursuit

Test one pursuing skeleton before scaling to two or three. Start with a speed of 4.8 m/s against the runner’s 6 m/s. Measure whether the skeleton can maintain pressure through turns without appearing beside the player unexpectedly.

Use a navigation region and agent to explore pursuit around corners. Give the skeleton a visible wind-up, attack and recovery. Test how a pursuer handles an opening pit, blocked passage or arrow stun. Use footsteps, bone sounds and a visible proximity cue to communicate threats outside the camera view.

## Minimap and route choices

Place a north-up overhead map in the bottom-right corner. Keep the timer at the top center, health at the upper left and score at the upper right.

- Mark the runner with a cyan triangle that rotates with their facing direction.
- Show walkable passages, walls and two or three gates. Match each gate to a distinct symbol and color in the world.
- Draw dotted routes from the current position to each reachable exit. Emphasize the path the player is following while keeping alternatives visible.
- Update the marker as the runner moves. Recalculate paths when the runner changes cells or a passage opens or closes. Check that a blocked route disappears and returns when passable.
- Use the shared maze layout for geometry, navigation and map drawing. For a grid layout, test `AStarGrid2D` for route calculation and a custom `Control` in a `CanvasLayer` for drawing.

Test direct access to gates first. Optional treasure can reward detours. Compare route times with the three-relic demo.

| Proposed gate | Second location | Main challenge |
| --- | --- | --- |
| A · Green | Overgrown Ruins | Navigate roots, vines and pits |
| B · Blue | Flooded Catacombs | Cross bridges and narrow platforms |
| C · Orange | Burning Temple | Time movement past fire jets and crushers |

Reaching a gate selects one second location. Carry the remaining time into that area and end the run at its final escape, on loss of health or when time expires. Compare completion times and player choices before assigning difficulty bonuses.
