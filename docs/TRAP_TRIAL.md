# Trap run

Open [the trial](../game/trap_trial.tscn) and press **F6**. Tap W or move the left stick forward. Steer with A/D or the stick, jump with Space or the south button, and restart with R or the north button. F5 still starts the original tomb.

The turquoise line marks 50 m. Watch for a glowing strip on the floor, a raised plate between two wall sockets, then two open gaps. Each warning appears ahead of the jump prompt so you can judge the approach with sound muted. The corner view follows the runner and points in the direction of travel. It shows only 13 m of the practice lane and has no destination data.

| Position | Danger | Avoidance |
| --- | --- | --- |
| 10 m | Retractable spikes | Jump when the cue changes to “Jump now”. |
| 20 m | Stepping on the plate fires a horizontal arrow between wall sockets 2.25 m farther ahead. | Jump over the plate or run along either edge. |
| 32.5 m and 42.5 m | Missing floor sections span the corridor. | Jump each 2 m gap separately. |

## Integration contract

Place the reusable scenes from [game/traps](../game/traps/) on flat ground. The origin is at floor height, with the runner approaching from local +Z toward −Z. A yaw of −90° fits a +X lane. Place the wall arrow on a straight section with room for its sockets.

- Call `advance(runner, delta)` on each [timed trap](../game/traps/timed_trap.gd) once after the runner moves. Call `reset()` when starting over. Each instance owns its state and warning material.
- `phase_changed` reports Idle, Warning, Active and Recovery. `hit(body)` fires at most once per activation. The wall trap also emits `pressed` when the 2.52 m plate is depressed. Only the assigned Player body can trigger or be hit by these traps. Each query follows its moving Blender part.
- Adjust warning distance, warning time, active time and recovery time in the inspector. Spikes warn at 6 m, rise after 0.65 s and extend 0.70 m above the floor. The plate starts a 0.37 s delay when pressed. The arrow travels horizontally at 0.71 m above the ground.
- The [trial session](../game/trap_trial.gd) applies a 0.48 s stumble to either hit. The target speed drops to 22% during the stumble, then recovers. Steering and gravity remain active. There is no player brake or health counter.
- The [pit](../game/traps/pit.tscn) is a visual rim and Player-only fall trigger. Remove the floor mesh **and collision** for 1 m on each side of its centre. The [practice lane](../game/traps/trial_lane.gd) demonstrates the cut. Falling 0.55 m below the surface ends the run. The pursuer jumps before the edge.
- The [Blender source and export instructions](../art/README.md#trap-models) describe the moving parts. The guard's catch event ends the run immediately and plays a separate one-shot reach.

## Verification and handoff

The [trial test](../tests/trap_trial.gd) exercises full-speed jumps, a sidestep, both individual hits, catch-up, both falls, restart during a shot and the reach animation. At 60 physics ticks/s a centre-line run got about 0.93 s between the first warning and spike contact. One hit left time to recover. Two consecutive hits let the guard catch up near 23.4 m. These are measured outcomes for the current starting gap and speeds.

Konstantine's maze and nearby minimap are still on his branch. In an isolated copy using `ab60294`, the runner jumped a spike trap at `TrapAnchor_1_0_0`, turned, climbed the ramp and reached the upper exit with the guard pursuing. The muted render showed the north-up minimap updating the nearby cells and elevation markers without showing exit IDs or destinations. The trial's overhead camera is specific to this practice course.

Before final placement, review the timings with Konstantine and watch a new player try the route without spoken instructions. Record whether they anticipate the wall shot, recognize both missing floor sections and can read the map while turning.
