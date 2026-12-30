# Tombie 3D development checklist

> This checklist predates the current [game idea](GAME_IDEA.md). Treat conflicting gameplay tasks as outdated until the checklist is revised.

Work through the [roadmap](ROADMAP.md#third-person-build-order) one playable change at a time. Use the [game design](GAME_DESIGN.md) for starting measurements. Check off each task after verifying it. Save results that illustrate how Rider and JetBrains Air helped us solve a problem for the [AI workflow story](ROADMAP.md#ai-workflow-evidence).

## 1. Technical foundation

- [x] Document [object responsibilities, component boundaries and state transitions](TECHNICAL_DESIGN.md).
- [x] Enforce typed declarations and record coding, [scene](TECHNICAL_DESIGN.md#reusable-scenes) and [version control](TECHNICAL_DESIGN.md#testing-and-version-control) conventions.
- [x] Configure named input actions and five 3D physics layers. Test player-only triggers.
- [x] Keep the overhead scene playable with F6 and set the third-person demo as the F5 scene.
- [x] Add [local test commands](../README.md#automated-checks) and a [GitHub Actions workflow](../.github/workflows/godot.yml).
- [x] Run the [maze checks](../tests/check.gd) and record a [baseline for each gate](ROADMAP.md#functional-checks) before changing movement.

**Verified locally** — The overhead grid tests reached the intended gate in 17 of 18 attempts. A separate physics test took the third-person runner through all three relics and the gate.

## 2. Player movement and camera

- [ ] Build a straight corridor, a low obstacle, a right-angle bend and a T-junction from simple shapes with collision.
- [x] Add automatic running, continuous steering, gravity, wall collision and instant restart to the `CharacterBody3D` runner.
- [x] Blend idle, running, rising, falling and landing poses. Test jump buffering, ledge jumps and air control.
- [x] Test keyboard and simulated gamepad bindings. Record [jump measurements and controller usage](TECHNICAL_DESIGN.md#using-the-runner-in-the-movement-course).
- [ ] Playtest analog steering and button placement with a physical controller.
- [x] Mount a `Camera3D` on a `SpringArm3D`.
- [ ] Compare mouse steering with assisted turns using the [v0.2 playtest](GAME_DESIGN.md#v02-playtest).

**Playtest** — Jump the obstacle at speed, hug the inside corner, try both branches and double back. Keep the runner and landing area visible. Record the running jump distance for pit design.

## 3. Environment and level architecture

- [ ] Dress the same bend with stone walls, torchlight and cool shadows. Put a recognizable landmark at the junction.
- [ ] Place a sample gate and a pressure plate along the route. Give each a distinct silhouette.

**Playtest** — Run through at full speed. Ask a new player to point out the plate and the exit before reaching either one.

- [ ] Turn the floor, wall, bend, junction, chamber and gate into reusable scenes with matching edges and collision.
- [ ] Record walkable connections and gate IDs in one layout that level construction, enemy navigation and the minimap can share.

**Playtest** — Assemble a loop with a shortcut. Run it both ways and check every seam for snags, gaps and camera clipping.

## 4. Gameplay components

- [ ] Give the player health, temporary protection after a hit and a last safe floor position.
- [ ] Give the run one 120-second clock that starts on first movement, a score and a final result.
- [ ] Connect one collectible and one gate to the run. Test pickups and scoring without the HUD.

**Check** — Leave the runner idle, start moving, collect an item and take two hits during one protection period. Confirm the clock starts on movement, the pickup scores once and only one heart is lost.

## 5. Traps

- [ ] Give each trap an idle phase, a visible warning, an active phase and recovery. Tune the delays through Resources.
- [ ] Connect a pressure plate to a wall launcher. Show the warning, fire one volley and reset the launcher.
- [ ] Add a shaking floor that opens into a pit. Use the measured jump distance to set its width. Return a fallen runner to safe ground.

**Playtest** — Avoid each trap, then trigger it deliberately. Check that one volley cannot drain every heart and that the runner can move after a fall without immediately falling again.

## 6. Skeleton AI

- [ ] Give one skeleton a path around the bend, a visible attack wind-up and time to recover after a swing.
- [ ] Try luring it through arrows and across the opening floor. Decide when it should stop, reroute or recover.

**Playtest** — Escape once by outrunning the skeleton and once by using the trap. Check that the player can explain why each attempt succeeded or failed.

## 7. Vertical slice

- [ ] Combine the runner, skeleton, one trap, a collectible and a gate in a [20–30 second chase](ROADMAP.md#vertical-slice).
- [ ] Finish the lighting, character animation, danger cues, health display, score screen and reset for this section.

**Playtest** — Watch a newcomer try the chase without coaching. Check whether they can spot danger, explain the result and start a second run.

## 8. Full gameplay loop

- [ ] Expand the tested section into the Forgotten Tomb. Give each gate a distinct symbol and offer a choice between a direct path and a treasure detour.
- [ ] Track the selected gate alongside the shared clock, health and score. For this test, end the section at the gate and record time remaining.

**Playtest** — Reach every gate with pursuit and traps active. Compare the fastest route and a detour to each gate. Record how much time each leaves for stage two.

- [ ] Connect one gate to the Overgrown Ruins. Carry the remaining time, health and score into the new location.
- [ ] Add the final escape, loss of all hearts and timeout. Freeze the result once and reset the entire run on restart.
- [ ] Once the first route is reliable, add the Flooded Catacombs and Burning Temple if time permits. Test each [route challenge](GAME_DESIGN.md#minimap-and-route-choices) separately.

**Playtest** — Finish each branch within the shared two minutes. Cross a gate with only a few seconds left and verify that the clock still expires. Restart after each outcome.

## 9. UI and competition

- [ ] Draw the north-up minimap in the lower right. Show facing, passages and gate symbols. Recalculate routes when a passage changes.
- [ ] Display hearts from the player's health component and time and score from the run. Show damage, protection and nearby danger even with sound muted.
- [ ] Display the personal best and local leaderboard offline. Save each finished run once and automatically reset the game for the next visitor.

**Playtest** — Close a shortcut while the player approaches it. Check that the map drops the blocked path and a newcomer can still find the chosen gate. Confirm the score survives a restart and the next player starts at zero.

## 10. Polish and game feel

- [ ] Synchronize footsteps, skeleton swings, trap sounds and impact effects with their gameplay events.
- [ ] Compare route times, damage and scores. Change one variable at a time and replay the same route to measure its effect.

**Playtest** — Give a newcomer one run with sound muted. Ask what hurt them, where they were heading and what they would try next.

## 11. Testing and optimization

- [ ] Verify automated coverage of movement, damage, route changes, stage transitions and reset.
- [ ] Export the Windows build. Test it offline on booth hardware, including focus loss, manual restart and automatic reset.
- [ ] Measure the [performance and repeat-session targets](ROADMAP.md#playtesting). Profile failures, fix them and rerun the same scenarios.

**Playtest** — Let two visitors play back to back without coaching. The second player should start with full health, 120 seconds, zero points and no input carried over from the previous run.

## Release

Complete the [Category 3 submission checklist](ROADMAP.md#release-and-hackathon-submission), including the public gameplay video and the direct link to the bonus case study.
