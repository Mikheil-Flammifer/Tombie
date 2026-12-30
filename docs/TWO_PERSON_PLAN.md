# Tombie: detailed two-person plan

This is the working development plan for the [game idea](GAME_IDEA.md) and the Cloud9 × JetBrains Category 3 hackathon. It replaces the older phase-by-phase feature-branch plan. The game idea remains the source of truth for player-facing decisions; older documents may contain superseded ideas.

## People and branches

| Person | Long-lived branch | Primary responsibility |
| --- | --- | --- |
| **Konstantine** | `konstantine` | Godot camera, environment, maze layout and variation, minimap, navigation data, level assembly and integration. |
| **Mikheil** | `mikheil` | Godot runner, skeletons, traps, run state and scoring; original 3D modeling, rigging and animation in Blender. |
| **Both** | `main` through reviewed merges | Agree on interfaces and game decisions, review each other's work, playtest, verify builds and prepare the submission. |

Each person works on their own branch; `main` contains work that has been reviewed and tested together. This is a division of ownership, not a prohibition on helping each other. Agree before changing the other person's files.

### Starting point when the plan was written

- `main` contains the automatic-running prototype and a separate collision playground. The two are not yet integrated. The prototype still has one fixed maze, a full minimap, three relics, one gate, a timer and a results screen.
- The separate camera rig was developed and pushed on `feature/camera-rig`; it follows a target, accepts look input and has collision tests. Konstantine's new `konstantine` branch starts from that work, so **do not reimplement or cherry-pick the camera onto it again**. It is not yet on `main`.
- Mikheil should create `mikheil` from the latest `main` once he has safely preserved any local work. If he already has unpublished work, inspect and preserve it first, then agree how to bring it into his branch. Do not overwrite or reset it.
- This plan was first written on `konstantine`; Mikheil can read it on `main` **after it is merged** or on `konstantine` after that branch is pushed. Do not assume either step has happened.
- A local editor-generated `project.godot` change exists in Konstantine's workspace. Preserve and inspect it separately; do not silently commit it as part of this plan or discard it.

## Game requirements

The release is a single-player, third-person, approximately two-minute event-booth game. An adventurer runs automatically through an underground ancient tomb. The player steers smoothly, jumps and cannot voluntarily stop or slow down. Skeletons pursue from behind; if they catch the player, the run ends. Entering a dead end is an immediate loss, with danger signaled fairly before the player commits.

The first maze has several recognizable exits. Each leads to a different second maze, but the player does not know the destination in advance. Escape the second maze to win. Some corridors rise or descend; layout or elements vary between runs. A small corner minimap shows the nearby area only. Visual direction: dark, warm, adventurous and readable at running speed. Support keyboard and controller. A third round is outside the initial release.

Scoring, whether the two minutes are a hard timeout, exact trap penalties, relics and certain presentation details are not agreed yet. Treat any early implementation as a playtest proposal, not a final decision.

## Branch workflow

### Initial setup

Konstantine continues on `konstantine`. When ready to share, he commits his own reviewed work and pushes it with `git push -u origin konstantine`. This branch already includes the camera rig commit from `feature/camera-rig`.

Mikheil starts from up-to-date `main`, **only if `mikheil` does not already exist locally or remotely**. First check `git status`, `git branch -a` and preserve any uncommitted work. Then:

```sh
git switch main
git pull --ff-only origin main
git switch -c mikheil
git push -u origin mikheil
```

If `origin/mikheil` already exists, check it out as a tracking branch instead of creating a competing branch: `git switch --track origin/mikheil`. If it already exists locally, switch to that branch. Neither developer should reset, force-push or delete the other's work to make a branch fit.

### Repeat for each milestone

1. Each developer commits small, coherent changes on their own branch and pushes it. Include scripts' generated `.gd.uid` files and original asset sources agreed below.
2. Make a pull request from the completed branch to `main`. Describe what works, the tests run, known limitations and any interface changes. The other person reviews it.
3. Merge **one branch at a time** into `main` after review and relevant tests. The other developer then updates their own branch from the new `main`, resolves conflicts with the file owner and reruns affected checks before their pull request is merged. Do not merge both branches into `main` without checking the combined result.
4. The integration owner named below makes the shared wiring change on their own branch after receiving the other component through `main`, then submits another reviewed merge. This avoids a third long-lived branch while still reviewing integration.
5. After every merge to `main`, both developers bring the latest `main` into their personal branch before starting the next dependent task. With local changes safely committed or otherwise preserved, for example:

```sh
git fetch origin
git switch konstantine       # Mikheil uses: git switch mikheil
git merge origin/main
git push origin konstantine  # Mikheil uses: git push origin mikheil
```

If the branch has diverged or a merge conflicts, inspect the changes; resolve them together rather than using a destructive reset. Git pull/push on one personal branch does not update the other branch automatically. Keep the other developer informed when shared interfaces change.

### Shared-file rules

| Files / areas | Owner and rule |
| --- | --- |
| `game/camera/`, maze layout/level files under `game/levels/`, minimap component and their tests | Konstantine. Mikheil requests changes or reviews them. |
| `game/player/`, `game/enemies/`, `game/traps/`, `game/core/`, their tests | Mikheil. Konstantine requests changes or reviews them. |
| Original Blender sources and exported character, skeleton, prop and modular environment models | Mikheil owns source assets and naming; Konstantine integrates environment assets into levels after they agree on sizes and pivots. |
| `game/tomb.gd`, `game/tomb.tscn`, session composition, `project.godot`, existing HUD, README and CI | Shared. The current milestone's integration owner makes the edits after agreeing on the interface. Only one person edits each shared file at a time. |
| Test coverage and asset credits | Each developer adds tests and source/rights information for their work; integration owner connects shared checks. |

Run the suites in the [README](../README.md#automated-checks) plus new feature tests. Inspect output for `SCRIPT ERROR` and `ERROR` as well as exit status; Godot may log errors without a nonzero exit. Use the editor and a physical controller for visual, collision and feel checks. Headless tests cannot establish camera comfort or visual clarity.

## Shared interfaces and starting values

Before implementing a component that consumes another person's work, agree in the PR or a short note on its inputs, outputs, ownership and units. Use metres and seconds. Level layout data should eventually supply geometry, path connections, height/floor information, spawn, dead-end markers and exit IDs to the minimap and chase. A run/session controller owns transitions and outcome; levels, traps and skeletons report events rather than independently ending a run.

| Parameter | Starting point, to tune together |
| --- | --- |
| Runner height / radius | 1.8 m / 0.34 m |
| Running speed / gravity | 6 m/s / 22 m/s² |
| Target jump height | 1.2 m |
| Corridor width / wall height | 5 m / 5 m |
| Camera distance / FOV | 3.65 m / 65° |

The existing automated movement test measured roughly 1.26 m jump height and 4.10 m travel under its test conditions. Measure again after integration before finalizing obstacle dimensions.

## Milestone 1: runner, camera and playground

**Goal:** integrate the current automatic runner, separate camera and movement playground without breaking the default scene.

### Konstantine — `konstantine`

- [ ] Review the existing `game/camera/` rig and [integration contract](../game/camera/README.md) on this branch. Its current interface accepts an assigned target, mouse/stick look input and reports smoothed world yaw.
- [ ] Test follow smoothing, pitch limits, mouse/stick sensitivity, spring-arm wall collision and gradual recovery. Improve tests for real problems discovered, especially corner visibility.
- [ ] Keep the rig independent of the runner and do not capture input twice. Agree with Mikheil whether mouse/camera look also changes running direction; preserve nonstop movement either way.
- [ ] Review the integrated playground for clipping and visibility at speed. Do not edit Mikheil's runner files in parallel.

### Mikheil — `mikheil`

- [x] Keep automatic running, smooth steering, jump and existing tests working.
- [x] Document [how the integration layer supplies camera yaw](TECHNICAL_DESIGN.md#using-the-runner-in-the-movement-course) and make the built-in pivot and arm optional.
- [x] Keep `game/tomb.tscn` playable while the separate rig is introduced. Maintain keyboard and gamepad movement bindings.
- [x] Prepare an original [Blender adventurer blockout](../art/README.md). The animated placeholder stays in both playable scenes.

### Handoff and acceptance

The [playable playground](../game/movement_playground.tscn) uses the camera and level already on `main` at `a392e79`. See the [route and measured results](MOVEMENT_PLAYGROUND.md#milestone-1-checks). Joint playtesting, physical controller verification and Konstantine's camera review remain open.

Merge reviewed camera and runner interface work into `main` one at a time. **Mikheil owns integration** on `mikheil`: create a separate playable playground composition containing the level, runner and camera; use `Spawn`, face +X and ensure only one current camera and one input path. Konstantine reviews the camera. Both test a straight corridor, 90° bend, T-junction, narrow passage, both jump blocks, open area, restart and wall recovery. Verify keyboard/mouse and a physical controller. Record missed turns, camera clipping and jump distance. Do not call this complete until it has been visually playtested.

## Milestone 2: maze layout and first chase

**Goal:** a short playable chase with a meaningful route, ramp, catch and immediate dead-end loss.

### Konstantine — `konstantine`

- [ ] Define a reusable maze layout format: walkable connections, floors/heights, spawn position and facing, at least two exit IDs, and explicit dead-end regions. Share the format with Mikheil before he connects pursuit.
- [ ] Build a small first-maze greybox using 5 m corridors as a starting point, with a ramp up/down, corners, one obvious route choice, at least one dead end and recognizable exits.
- [ ] Provide collision on floors, walls and ramps. Ensure the runner, camera and skeleton can traverse connections without gaps or unexpected barriers.
- [ ] Add automated layout checks: valid spawn, connected intended exits, valid dead-end markers, and stable results for fixed layouts or seeds. Use simple test geometry until gameplay works.
- [ ] Integrate Mikheil's first environment module only after its size, pivot and collision contract are agreed; keep collision separate from visuals where practical.

### Mikheil — `mikheil`

- [ ] Implement a reusable skeleton pursuer that receives a player target and a navigation/path source; do not hard-code a particular level scene.
- [ ] Expose tunable chase speed and catch distance, plus a single catch event. Test bends, ramp navigation, delayed runner progress, catch once and reset.
- [ ] In Blender, block out an original skeleton with a clear silhouette. Set the scale against the agreed runner height; prepare a simple reusable rig and running/chase animation if time permits. A placeholder mesh is acceptable until mechanics work.
- [ ] Export a first modular tomb kit for testing: straight wall, floor, corner and ramp. Provide Blender source and exports, consistent 5 m module alignment and documented pivots. Konstantine supplies the exact connection and collision requirements.

### Handoff and acceptance

**Konstantine owns integration.** Agree on path data and catch/dead-end event names before coding; integrate the maze and skeleton after both are on `main`. End the run immediately on catch or a designated dead end, without requiring the skeleton to physically reach the player at a dead end. Test that the approach is visible early enough for a fair choice. A short slice must allow a player to reach an exit, be caught, lose at a dead end and restart cleanly.

## Milestone 3: traps, local minimap and readable art

**Goal:** one fair, avoidable hazard and an informative nearby map while the chase continues.

### Konstantine — `konstantine`

- [ ] Build a small corner minimap that reads the shared layout data and follows the runner; clip or limit it to nearby space rather than displaying the entire maze.
- [ ] Agree how the map handles orientation and multi-level overlaps. Show elevation or the active floor clearly enough to avoid misleading players on ramps.
- [ ] Test updates during movement, turns and vertical transitions; ensure second-maze destinations remain hidden before exit selection.
- [ ] Place trap attachment points and incorporate Mikheil's modular assets without changing their gameplay collision. Improve warm lighting and silhouettes only enough to keep hazards and exits readable.

### Mikheil — `mikheil`

- [ ] Agree on a first trap and its consequence with Konstantine. Build at least one reusable trap with an obvious warning, active state and reset; the player can avoid it at running speed, including by jumping where appropriate.
- [ ] Expose trap events and tunable timings. A trap must not grant the player a voluntary brake; if it impedes progress, the skeleton can close the gap. Do not invent a final health or instant-death rule without agreement.
- [ ] In Blender, create an original matching trap model with separate moving parts or animation as needed. Align its warning and collision volume with the Godot trap.
- [ ] Develop the skeleton's basic run and catch animations, then import and validate them on the actual Godot character scale.

### Handoff and acceptance

**Mikheil owns integration.** Test warning time at actual running speed, collision, chase catch-up, replay/reset and minimap readability with sound muted. A new player should be able to identify the danger before reaching it. No map element should reveal the surprise destination.

## Milestone 4: two rounds, branching exits and variation

**Goal:** a complete run through two different stages with replayable variations.

### Konstantine — `konstantine`

- [ ] Agree on the minimum number of exits and second mazes; use **at least two** as the initial implementation target, subject to the team's decision.
- [ ] Build the first maze and a different playable second maze for each first-stage exit. All exits must be recognizable as exits, while the destination remains unknown to the player.
- [ ] Add controlled variation between runs, such as tested layout variants or seeded module choices. Do not assume full procedural generation is necessary.
- [ ] For each supported seed or variant, validate that the spawn and required exits are reachable, stage transitions are valid, collision geometry is traversable and there are no unintended softlocks. Record the seed for debugging.
- [ ] Include rising/descending corridors where playable and camera-tested; use agreed modular models to distinguish areas without exposing destinations in advance.

### Mikheil — `mikheil`

- [ ] Own the session/run state: start, first stage, transition, second stage, win, caught/dead-end loss and fresh restart. Document event inputs and state transitions.
- [ ] Connect each exit ID to the agreed different destination; preserve intended run state across the transition and prevent duplicate transitions or outcomes.
- [ ] Reset skeletons, traps, stage state and player input reliably for the next visitor. Keep the hard-timeout decision configurable or undecided until agreed.
- [ ] In Blender, expand the modular kit with reusable doorway/exit frame, pillars and distinct second-maze dressing. Reuse components; do not create an expensive unique asset for every corridor.

### Handoff and acceptance

Agree on exit IDs, destination mapping, layout data, seed and ownership before either person implements dependencies. **Konstantine owns integration.** Test every exit to its distinct second maze, every final win, caught and dead-end losses in both stages, repeated restarts, and representative seeds/variants. Measure full-run times; tune toward approximately two minutes. Two stages are the initial scope; a third is future work.

## Milestone 5: scoring, booth flow and polish

**Goal:** a coherent, replayable booth experience and an explainable result.

### Konstantine — `konstantine`

- [ ] Refine maze lighting, visibility and camera comfort in the agreed dark, warm adventure style. Distinguish exits, traps and route boundaries without requiring audio or color alone.
- [ ] Add Mikheil's finalized environment assets, checking scale, pivots, collisions, seams, occlusion and performance. Keep the minimap consistent with the final layout.
- [ ] Profile representative scenes and fix level-side frame-rate or visibility problems on target booth hardware.

### Mikheil — `mikheil`

- [ ] After agreement, implement and test a score formula, any hard time limit, results and optional local best/leaderboard. Decide together whether relics remain; the current relic score is only a prototype.
- [ ] Provide clear start instructions, outcome and fast restart with both keyboard and controller. Ensure a new visitor does not inherit the previous player's held inputs or temporary state.
- [ ] Finalize original adventurer, skeleton and essential animations in Blender. Prioritize readable run, jump, catch and results over extra cosmetic variants. Confirm imported animations play correctly in Godot.
- [ ] Maintain an asset inventory: who made each model, where the source is, license/permission for external materials and what changed. All final assets must be suitable for the submission.

### Handoff and acceptance

**Mikheil owns integration.** Observe newcomers without coaching. Record how long they take, missed controls, cause of defeat, camera visibility, trap fairness, success rates and desire to replay. Check offline play, sound-muted cues, controller use, restart and scores over repeated sessions. Both approve changes to scoring and game feel.

## Blender-to-Godot asset agreement

Mikheil owns modeling and source files; Konstantine owns level placement and environment integration. Agree on the initial kit and dimensions before modeling. Prioritize one fully tested corridor module and one character/skeleton over a large asset backlog.

1. Use original designs and presentation. If using third-party reference, textures, sounds or models, record their source, license and attribution requirements; avoid copying Riot assets or recognizable protected characters.
2. Work at real-world scale: 1 Blender unit = 1 metre. Agree the runner's origin and facing, floor level, door/corridor clearances, grid snapping, ramp endpoints and each module's pivot before export. Target the shared dimensions above, then verify in Godot.
3. Keep `.blend` source files and their associated textures in agreed repository asset folders. Export reusable runtime assets as `.glb` unless the team agrees on another format. Use clear names, applied transforms where appropriate, sensible object origins and embedded or reliably linked textures.
4. For animated assets, agree on skeleton/rig, clip names, facing direction and whether motion is in-place; the code owns player translation unless explicitly agreed otherwise. Export a small test first, then verify animation playback, orientation, material appearance, scale and re-import behavior in Godot.
5. Prefer simple Godot collision shapes aligned with the visible model. Test camera and runner clearances after replacing greybox geometry. Record polycount, texture sizes and performance on target hardware; choose budgets together after profiling rather than assuming them.
6. Commit source and exports together when both are ready, along with attribution and Godot import metadata when required. Avoid large generated caches and local builds. Check repository hosting limits before adding large binaries and agree on Git LFS if necessary.

## Milestone 6: testing and hackathon submission

Both developers freeze new features, fix defects, and run the complete automated suite and physical playtests on the target build. Test all exit branches and representative variations, keyboard and controller, camera corners, traps, dead ends, repeated sessions, offline use, focus loss and the exported build's installation path. Check visibility with sound muted and profile performance on booth hardware.

- [ ] Verify the current official rules, submission specifics and deadline from the organizers; the older roadmap is not the sole source.
- [ ] Ensure the public repository contains all required source, assets, instructions and the root open-source license. Produce a judge-accessible working build and verify its link.
- [ ] Write the project description and methodology, naming the JetBrains tools actually used and explaining their roles.
- [ ] Record a public YouTube demo no longer than three minutes showing a real end-to-end run, chase, trap, exit choice, second maze, result and replay.
- [ ] Check asset rights and Riot developer-policy requirements where applicable. Keep the presentation and assets original.
- [ ] Update the optional [AI workflow case study](../AI_SHOWCASE.md) with each developer's real problem, JetBrains/Codex workflow, human decisions and evidence. Do not invent tool usage or outcomes.
- [ ] Select Category 3, verify every public link and submit.

## Decisions to make together

Record decisions before building the dependent work: camera look versus running direction; how dead ends are signaled; first trap and consequence; minimap rotation and vertical display; number of exits and destination mazes; what varies between runs; score and persistence; hard timeout versus target duration; whether relics remain; and asset dimensions/rig conventions. Temporary values used in a prototype are not final agreement.
