# Tombie: two-person development plan

This is the working plan for the [game idea](GAME_IDEA.md) and Cloud9 × JetBrains hackathon Category 3. It supersedes the older roadmap where they conflict. Names below are from our conversation:

- **Environment developer (you):** camera, levels, maze layout and visual readability.
- **Gameplay developer (your friend):** runner, skeletons, traps and run rules.
- **Together:** agree on interfaces, review changes, integrate, playtest and prepare the submission.

## What we have

- The main 3D scene has an automatic runner, steering, jump, keyboard and gamepad input, an attached camera, a fixed maze, a full minimap, relics and one gate.
- The separate [movement playground](MOVEMENT_PLAYGROUND.md) has simple geometry and collisions, but no runner or camera connected yet.
- Five headless test suites cover existing gameplay, the playground and player movement. Physical controller testing and visual playtesting remain necessary.
- This is a prototype: skeleton pursuit, 3D traps, a nearby-only minimap, random variation, two-stage progression and multiple destination mazes remain to be built. Relics and the current scoring rules are prototype behavior, not final requirements.

## Design boundaries

Keep these decisions throughout development:

- Single player, third-person, underground ancient tomb, dark warm adventure mood.
- The character runs forward automatically; steering is smooth and free, with no voluntary stop or slow-down. Support keyboard and controller; jumping avoids obstacles.
- Skeletons chase from behind and can catch the player when progress is impeded. Entering a dead end causes immediate defeat. Make dead-end danger readable before a player commits.
- Two rounds for the initial release. The first maze has multiple recognizable exits; each leads to a different second maze without revealing its destination in advance. Escape the second maze to win.
- A small corner map shows the nearby area, not the full maze. Vary the maze between runs while keeping all intended exits reachable.
- Aim for approximately two minutes per run. Whether this is a hard limit, exact scoring and individual trap consequences are **undecided**; do not treat prototype choices as approved final rules.

## How to work on branches

1. At the start of each phase, both update `main` from the remote. Create a fresh branch from that same updated `main` using the names below.
2. Work within the ownership listed for the phase. Do not independently edit the same shared scene, configuration, README or workflow. If a shared change is needed, agree on it and have the **integration owner** make it after both branches are ready.
3. Push each branch and open a pull request to `main`. Review each other's changes. Merge one branch, then update the other with the latest `main`, resolve conflicts and rerun affected checks before merging.
4. The named integration owner creates a short integration branch from the newly updated `main`, wires the components together and opens a separate pull request. Both playtest that result before the next dependent phase.
5. Do not delete branches or overwrite uncommitted work without checking. Commit Godot `.gd.uid` files with their scripts. Keep local builds, generated caches and credentials out of Git.

Example starting commands, after committing or otherwise safely preserving local work:

```sh
git switch main
git pull --ff-only origin main
git switch -c feature/your-task-name
```

Run the five suites listed in the [README](../README.md#automated-checks), including any new tests, before integration. Review the Godot output as well as the exit code: script errors can be logged even when the process exits successfully. Playtest in the editor and on actual controller hardware for changes that affect feel or rendering.

## First: camera and playground integration

**Goal:** an independently playable movement playground with the current runner and a separate camera, without changing the default game during parallel work.

| | Environment developer — `feature/camera-rig` | Gameplay developer — `feature/runner-camera-interface` |
| --- | --- | --- |
| Own | New `game/camera/camera_rig.gd`, `game/camera/camera_rig.tscn`, `tests/camera_collision.gd` | `game/player/runner.gd`, `game/player/runner.tscn`, `tests/player_movement.gd` |
| Build | Camera follows an assigned player; mouse and controller look, adjustable sensitivity, vertical limits, smooth follow, wall avoidance and recovery. | Keep automatic forward running, smooth steering, jumping and animation. Expose a small way to provide horizontal camera orientation; retain compatibility with the current tomb scene until integration. |
| Verify | Follow and corner visibility, wall clearance, recovery and pitch limits. | Existing movement tests pass; steering and jumping work without relying on a particular camera node path. |

**Agree before coding:** camera receives an explicit target; the runner receives or can query camera yaw through a documented interface. Pick the method names together. The current runner owns `Pivot/Arm/Camera` and uses them in `look()`, `reset_at()` and visibility logic, so removal needs a coordinated compatibility change. Decide whether mouse look changes running heading or only the view; the current demo changes both. Do not accidentally add braking, reverse or fixed lanes.

**Integration owner: gameplay developer**, on `integration/movement-playground`. Instance the playground, runner and camera rig in a new integration scene; position the runner at `Spawn` facing +X. Ensure only one camera is current and avoid duplicating input handling. Keep `game/tomb.tscn` playable. Environment developer reviews camera behavior. Test the straight, bend, T-junction, narrow passage, both jumps and the open area with keyboard/mouse and controller. Record running jump distance, missed turns, clipping and whether obstacles are visible in time.

**Done when:** a new player can start, steer continuously, jump and restart in the playground; camera collisions recover smoothly; both agree the view remains usable at full speed. Tune rather than assume that the following starting values are final:

| Setting | Starting value |
| --- | --- |
| Character height / radius | 1.8 m / 0.34 m |
| Run speed / gravity | 6 m/s / 22 m/s² |
| Target jump height | 1.2 m |
| Corridor width / wall height | 5 m / 5 m |
| Camera distance / FOV | 3.65 m / 65° |

The existing movement test measured about 1.26 m jump height and 4.10 m distance under its automated conditions; confirm in the integrated scene before sizing hazards.

## Phase 2: maze foundation and chase

**Depends on:** the integrated movement playground.

| | Environment developer — `feature/maze-layout` | Gameplay developer — `feature/skeleton-chase` |
| --- | --- | --- |
| Own | New layout resources and scenes under `game/levels/` and their dedicated tests. | New `game/enemies/` skeleton scene and pursuit scripts, with dedicated tests. |
| Build | A small first-maze layout with connected corridors, a ramp up/down, spawn, marked dead ends and at least two exit IDs. Start with simple geometry. Expose walkable connections and heights for navigation and minimap. | A simple skeleton that follows a supplied runner, remains behind through turns and triggers a catch event on contact. Supply speed and catch distance as tunable values. |
| Verify | Floor and wall collision, navigable ramp, reachable exits and reproducible layout data. Test multiple seeds or variants if randomness is introduced. | Catch occurs once, pursuit navigates bends, and the skeleton can close the gap when the runner is held up. Reset clears pursuit state. |

**Shared contract:** agree on coordinate system, spawn/facing, layout connection data and a `caught` event before building. Maze supplies data; the skeleton requests a path using that data or a Godot navigation interface chosen together. Avoid coupling the skeleton to a specific maze scene.

**Integration owner: environment developer**, on `integration/maze-chase`. Add the chase to a small playable maze. The integration owns the temporary scene and run wiring; neither parallel branch edits `game/tomb.gd`. Test pursuit from behind, corners, ramps, collisions and restart. Implement and test immediate dead-end defeat through a clear marked region or layout rule. The approach to a dead end must give a player a fair chance to recognize danger at running speed.

**Done when:** a short chase can be won at an exit or lost by catch/dead end, and a restart resets both actors. This is a vertical slice, not yet the final two-stage game.

## Phase 3: traps and local minimap

**Depends on:** the maze layout contract and chase slice.

| | Environment developer — `feature/nearby-minimap` | Gameplay developer — `feature/runner-traps` |
| --- | --- | --- |
| Own | New map UI component under `game/ui/` plus its dedicated tests. | New reusable hazard scenes under `game/traps/` plus their dedicated tests. |
| Build | A small corner map centered around the player, clipped to nearby maze geometry, including enough height/floor indication to avoid misleading the player on ramps. Consume the shared layout data. | At least one visibly telegraphed, jumpable trap. Expose events for triggering and its consequence; use tunable timings rather than hard-coded run-state dependencies. |
| Verify | Updates as the player moves and changes elevation; does not reveal the whole maze or second-stage destination. | Warnings are readable; the trap can be avoided at running speed and triggers its consequence only as intended. |

**Agree first:** choose the first trap's consequence and how it lets the skeleton gain ground; voluntary speed control must remain absent. Decide whether map rotation follows the player and how different elevations are displayed. Other trap types are optional until the complete game works.

**Integration owner: gameplay developer**, on `integration/traps-map`. Wire both components into the slice and test fair warning, collision feedback, chase pressure and map readability with sound muted. Keep exit destinations secret.

**Done when:** the trap, skeleton and nearby map work together in one repeatable chase without revealing the entire layout.

## Phase 4: two rounds and replayability

**Depends on:** a working slice and agreed run-state interface.

| | Environment developer — `feature/branching-mazes` | Gameplay developer — `feature/two-stage-run` |
| --- | --- | --- |
| Own | Maze definitions, stage scenes and generation/validation tests under `game/levels/` and dedicated tests. | Run-state and transition logic under `game/core/`, new session controller and dedicated tests. |
| Build | A first maze with at least two identifiable exits and a distinct second maze for each exit. Add modest seed-based variation that preserves correct connectivity and playable geometry, including vertical routes where practical. | Select the second stage by exit ID, preserve run state across the transition, finish only at its final exit, handle caught/dead-end outcomes and reset both stages cleanly. |
| Verify | Multiple seeds, every exit reachable, spawn valid, no trap/geometry blocks required routes, each exit maps to a different playable maze. | Each exit selects the right second stage without disclosing it ahead of entry; wins, losses and restart work exactly once. |

**Shared contract:** define exit IDs, destination mapping, seed and layout data together before either branch starts. Agree where the data lives and which component owns it. A destination's identity must not be visible to the player before choosing the exit. Include a reproducible seed in development logs to investigate failures.

**Integration owner: environment developer**, on `integration/two-stage-run`. Connect stage scenes and session logic, validate every branch, then play complete runs and measure actual duration. Keep scope to two stages; do not build a third stage yet.

**Done when:** every first-stage exit leads to its distinct second maze, each second maze has a reachable win, and a loss or replay never leaves old enemies, score or stage state behind.

## Phase 5: scoring, booth experience and polish

**Depends on:** complete two-stage runs. Agree on a score formula and whether two minutes is a hard limit before implementing either as final behavior. Decide whether to keep any relics; do not assume they are required.

| | Environment developer — `feature/tomb-presentation` | Gameplay developer — `feature/booth-results` |
| --- | --- | --- |
| Own | Original environment presentation, lighting, exit readability and asset-source notes; preserve level interfaces. | Score calculation, results, restart and any agreed local score persistence, with dedicated tests. |
| Build | Warm, dark adventure look using readable silhouettes and clear danger cues. Keep performance suitable for booth hardware. | Clear start instructions, score/outcome display, quick replay and clean player handoff. Support keyboard and controller throughout. |
| Verify | Players can see routes, traps and exits while running; essential cues work without sound. | Scoring is consistent, reset is clean and any stored scores survive restart only as intended. |

**Integration owner: gameplay developer**, on `integration/booth-ready`. Both observe new players without coaching. Record completion time, confusion, control errors, trap fairness, cause of loss and replay behavior. Tune toward a roughly two-minute run and test repeated offline sessions.

## Phase 6: release and submission

Both developers freeze features, fix defects and test an exported build on the intended booth hardware. Confirm keyboard, physical gamepad, audio-muted readability, display scaling, focus loss, restart, all branches and repeated sessions. Profile and fix performance problems before adding polish.

- [ ] Verify the current official rules, submission details and deadline before submitting; the older roadmap contains dates and should not be the sole source.
- [ ] Publish a judge-accessible build with accurate install and controls instructions; verify the public source repository and root license.
- [ ] Write the project description and methodology, identifying the JetBrains tools actually used and what each did.
- [ ] Record a public YouTube demo up to three minutes: start, running, chase, trap, exit choice, second maze, outcome and replay. Show actual working features.
- [ ] Check original asset rights and applicable Riot policies if the project takes inspiration from Riot titles.
- [ ] Complete the optional [AI workflow case study](../AI_SHOWCASE.md): each developer records a real problem, tool use, human review and verified result with links or evidence. Do not invent results.
- [ ] Select Category 3, verify all links and submit.

## Ownership of shared files

During parallel branches, one person at a time owns `project.godot`, `game/tomb.gd`, `game/tomb.tscn`, existing shared HUD, `README.md` and `.github/workflows/godot.yml`. The phase's integration owner updates them after merging the parallel work. Each developer owns their new feature's tests and documentation. When a new dependency needs a shared interface, agree on it first and write the contract in the relevant PR; avoid two incompatible independent implementations.

## Decisions to make together

Before the related phase, decide and record: camera look versus running direction; dead-end warning; first trap and consequence; map rotation and multi-level display; number of exits and distinct second mazes; which layout elements vary; score and persistence; hard timeout versus target duration; and whether relics remain. A temporary playtest choice is not a final design decision until both agree.
