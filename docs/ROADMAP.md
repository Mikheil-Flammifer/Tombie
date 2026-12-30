# Tombie 3D development roadmap

> This roadmap predates the current [game idea](GAME_IDEA.md). Its gameplay rules and priorities need revision where they conflict with that concept.

Tombie is a two-minute 3D tomb escape for a busy event booth. A visitor should be able to start without coaching, outwit a skeleton, choose a route and hand the controls to the next player.

**Current build** — The [third-person demo](../README.md#play-the-3d-maze) has an animated human runner, solid stone walls, a chase camera, a minimap, three relics and one escape gate. The [overhead maze](../game/main.tscn) remains playable separately.

**Next milestone** — Playtest the [runner and camera](GAME_DESIGN.md#v02-playtest) with new players. Measure corner visibility and jumping distance before designing traps.

## Third-person build order

Use the [phase checklist](DEVELOPMENT_LAYERS.md) for tasks and playtests. Dates are targets for December 2026 and January 2027. Test each change as it lands.

| Phase | Target | Ready to move on when… |
| --- | --- | --- |
| 1. Technical foundation | Dec 30–31 | Scene responsibilities, input actions, collision layers and baseline tests are clear |
| 2. Player movement and camera | Jan 1 | The runner can turn, jump and restart without losing sight of the landing area |
| 3. Environment and level architecture | Jan 2 | Reusable modules fit together and share one layout with navigation and the map |
| 4. Gameplay components | Jan 3 | Damage, protection, pickups, time and score can be tested independently |
| 5. Traps | Jan 3 | Players can anticipate, avoid and recover from arrows and pits |
| 6. Skeleton AI | Jan 4 | A pursuer rounds corners, signals attacks and reacts to traps |
| 7. Vertical slice | Jan 5 | A polished 20–30 second chase ends with a score and a clean restart |
| 8. Full gameplay loop | Jan 6–7 | One destination is playable through escape, defeat or timeout on the shared clock |
| 9. UI and competition | Jan 8 | A newcomer can find an exit, understand the score and replay offline |
| 10. Polish and game feel | Jan 9 | The action remains readable at speed with sound muted |
| 11. Testing and optimization | Jan 10 | The exported build meets the [booth targets](#playtesting) across repeated sessions |

Reserve **January 11** for the Windows package, gameplay video, documentation and bonus case study. Verify public links and [submit on January 12](#release-and-hackathon-submission).

### Scope decisions

Build the Forgotten Tomb → Overgrown Ruins route first. Add the Flooded Catacombs and Burning Temple only after the first route works end to end. Every visible, usable gate should lead to a finished challenge. If time is tight, cut extra destinations, enemy variants and cosmetic features first. Protect the results screen, clean reset and release testing.

## How we work

1. Define the player-visible outcome, the object responsible and a test that can demonstrate success.
2. Make the smallest playable change in typed GDScript. Follow the [component and signal conventions](TECHNICAL_DESIGN.md#composition-and-communication).
3. Run relevant automated checks, inspect the scene in Godot and playtest. Compare against the previous build when tuning.
4. Review the diff, mark verified tasks in the checklist, record useful evidence and commit the change with a descriptive message.

### AI workflow evidence

Build the [bonus case study](../AI_SHOWCASE.md) alongside the game. The first example covers an unintended gate choice discovered by simulating 18 routes. For each new example, record the problem, what we asked Codex through JetBrains Air to do, what we inspected or changed in Rider, the human decision and the verified outcome. Link the commit, test output or capture where practical.

| Candidate experiment | Evidence to collect |
| --- | --- |
| Camera clips at a bend | Same corner before and after a change, with missed turns recorded |
| Arrows hit during protection | Failing and passing damage tests for the same volley |
| New player inherits a previous run | Reset failures and session count from a repeatable offline test |

Report actual measurements and failed attempts. Label experiments as planned until they have results.

## Game design notes

### Core loop

1. Run into the Forgotten Tomb with the camera behind the character.
2. Evade skeletons, trigger arrow plates and jump over opening pits.
3. Use the bottom-right minimap to choose one of the escape routes. Test direct access to gates with optional treasure along the way.
4. In the planned second stage, complete the chosen location before the shared clock expires.
5. Escape or lose, see the score and hand the controls to the next player.

### Design principles

| Principle | Design question |
| --- | --- |
| Instant understanding | Can a player identify the runner and objective within five seconds? |
| Constant tension | Is there a reason to keep moving while still having time to read danger? |
| Meaningful decisions | Does the choice of gate affect the challenge or reward? |
| Quick replay | Can the next visitor start without staff assistance? |
| Skill expression | Do timing, route planning and better turns improve results? |

### Player and controls

The [overhead maze rules](../game/run.gd) provide a starting point for playtests.

| Parameter | Overhead value |
| --- | --- |
| Player speed | 4.6 tiles per second |
| Maximum health | 4 hearts |
| Damage per hit | 1 heart |
| Protection after damage | 3 seconds |
| Protection after collecting a key | At least 2.5 seconds |
| Time limit | 120 seconds |

Define how turns, acceleration, collision size, interactions and damage should feel. Test how early a player can press a direction before a corner. Evaluate whether a special ability would justify another control.

### Skeleton behavior

Both overhead pursuers use a shared distance map to chase the runner. Start with one well-tuned behavior. For future enemies, consider a cycle of patrol, detection, chase, attack and recovery. A skeleton that loses sight of the player could search before returning to patrol.

Specify detection distance, reaction delay, speed, attack range, cooldown, trap interactions and how difficulty changes over time.

| Possible enemy | Behavior | Skill tested |
| --- | --- | --- |
| Walker | Follows the runner | Navigation |
| Runner | Makes short bursts of speed | Reaction |
| Guardian | Protects an important passage | Timing |
| Hunter | Tries to intercept the runner | Prediction |

### Traps

Every hazard should have a readable sequence of inactivity, warning, danger and recovery. Let players see what caused a hit even with the sound off.

| Hazard | Warning | Consequence |
| --- | --- | --- |
| Pressure plate and wall arrows | Stone sinks, launcher openings move | Arrows cross the corridor after a delay |
| Opening pit | Floor shakes and sheds dust | Jump, change path or fall and recover at a safe spot |
| Floor spikes, overhead maze | Yellow outline and exclamation mark | Damage while raised |
| Falling stones | Ground shadow | Damage or temporary blockage |
| Swinging blades | Visible swing path | Damage |
| Collapsing floor | Cracks | Route temporarily closes |
| Poison cloud | Visible particles | Slow movement |

### Route progression

The Forgotten Tomb introduces routes to a second location. The table maps overhead gate labels to planned destinations.

| Overhead gate | Proposed 3D destination | Challenge | Difficulty |
| --- | --- | --- | --- |
| Green · Moss Garden | Overgrown Ruins | Navigate roots, vines and pits | Easy |
| Blue · Frost Vault | Flooded Catacombs | Cross narrow bridges and platforms | Medium |
| Red · Ember Pit | Burning Temple | Time crossings between fire jets and crushers | Hard |

Each route should offer a different decision or skill challenge. Make the risks visible before the player enters the gate.

### Target pacing for the complete run

| Elapsed time | Intended experience |
| --- | --- |
| 0–5 s | Identify the runner, movement and objective |
| 5–20 s | Explore and encounter the first danger |
| 20–45 s | Navigate under pressure |
| 45–60 s | Choose an exit |
| 60–90 s | Learn the second location's challenge |
| 90–110 s | Navigate the most difficult section |
| 110–120 s | Make the final escape |

Keep one clock across both stages. Skilled players can finish early. Measure actual completion times before changing layout or speed.

### Scoring

The third-person maze awards 100 points per relic, 500 for escaping and 10 per remaining second. The overhead maze awards 100 points per key, 500 for escaping, 10 per remaining second and 100 per remaining heart. When stage two exists, try a 250-point first-stage bonus, a 300-point damage-free bonus and a reward for harder routes. Check whether a skilled player can compete on each route before locking in the values.

## Art direction

The third-person demo uses an articulated adventurer, beveled stonework, warm torchlight and cool shadows. Use the [palette and modular kit](GAME_DESIGN.md#tomb-art-and-construction) in one corridor before dressing the full maze.

### Camera experiments

Test the chase camera at a right-angle turn and a T-junction. Compare manual mouse rotation and assisted alignment. Record how early players see a trap, whether walls hide the runner and whether jumping keeps the landing area visible. Reserve the overhead view for the minimap.

### Asset plan

- **Architecture** — plain, cracked and decorated floors, straight walls, corners, pillars and broken sections.
- **Props** — torches, bones, tombstones, barrels and chains.
- **Interactive objects** — gates, collectibles and traps with distinct silhouettes.
- **Effects** — dust, fire, fog and magic that preserve visibility.
- **Player animation** — idle, run, turn, hit, death and victory.
- **Skeleton animation** — idle, walk, chase, attack, stun and emergence.

Collect references for proportions, materials, lighting, interfaces and effects. Create original final assets and record their sources. Save the approved palette, concepts, reference board and camera comparisons in the planned `docs/ART_DIRECTION.md`.

## Vertical slice

Build **one representative 20–30 second section** at near-final quality before creating more locations.

- [ ] One animated runner and one skeleton
- [ ] One readable trap, collectible and gate
- [ ] A small reusable environment kit with final lighting
- [ ] HUD, damage feedback and clear interaction cues
- [ ] Score screen and restart
- [ ] Original sound effects and music if included

Review character scale, lighting, camera, performance and readability together. Record the approved direction so it can be repeated across the remaining levels.

## Polish and game feel

| Action | Feedback to explore |
| --- | --- |
| Running | Footsteps, dust and synchronized animation |
| Taking damage | Brief flash, impact sound and controlled knockback |
| Picking up a key | Sparkles, sound and HUD update |
| Skeleton approaching | Louder bone sounds and a clear visual cue |
| Trap activating | Visible warning and mechanical sound |
| Opening a gate | Light burst and stone movement |
| Final ten seconds | Timer pulse and rising tension |
| Victory | Celebration and score count-up |

Refine typography, scene transitions, shadows, materials and idle animations. Remove visual clutter and test with audio muted. Make essential cues understandable without relying on color alone.

**Beta milestone** — freeze feature work and focus on defects, tuning and stability.

## Testing and optimization

### Functional checks

Run all [automated checks](../README.md#automated-checks) from the repository root. The [third-person test](../tests/tomb.gd) follows a full escape route and checks the player, camera and handoff.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/tomb.gd
```

The [overhead tests](../tests/check.gd) exercise the grid rules. They try six key orders per gate with hazards enabled and cover pursuit, wall collision, idle time and timeout. Add coverage for trap recovery and route changes as these features arrive.

**Baseline** — On [commit 29c6cf9](https://github.com/Mikheil-Flammifer/Tombie/commit/29c6cf9) with Godot 4.7.2, the runner reached gate 1 in 6 of 6 attempts, gate 2 in 6 of 6 and gate 3 in 5 of 6. The suite passed because every gate had a winning route.

- [ ] Verify every objective and route is reachable.
- [ ] Check trap timing, score calculations and enemy navigation.
- [ ] Verify the timer and state across level transitions.
- [ ] Confirm reset clears all session data while retaining intended local scores.
- [ ] Test the exported build, including keyboard focus changes, fullscreen and different resolutions.
- [ ] Run repeated sessions offline, including inactivity and player handoffs.

### Playtesting

Observe newcomers without coaching. Record the time to first movement, objective recognition, first-stage completion, cause of death, confusing areas, preferred route, perceived fairness and voluntary replays.

These are internal targets for the complete game.

| Metric | Target |
| --- | --- |
| Understand basic controls | Under 5 seconds |
| Maximum session | 120 seconds |
| Typical completed run | 75–110 seconds |
| Manual restart | Under 2 seconds |
| Frame rate on booth hardware | Stable 60 FPS |
| Consecutive automated sessions | At least 100 |
| Unreachable objectives | Zero |
| Known crashes | Zero |
| Internet required to play | No |

Use Godot's profiler to investigate CPU and GPU time, memory, draw calls, lighting, navigation, allocations and scene loading. Repeat the same test after each performance change.

## Release and hackathon submission

The [official rules](https://cloud9.devpost.com/rules) and [submission specifics](https://cloud9.devpost.com/details/submission-specifics) are the references for the Category 3 entry.

**Deadline — January 12, 2027 at 11:00 a.m. PST, or 23:00 in Tbilisi.**

- [x] Publish a public source repository and root [MIT license](../LICENSE).
- [x] Include [source installation instructions](../README.md) and a playable first maze.
- [x] Start the [AI workflow case study](../AI_SHOWCASE.md).
- [ ] Export and test a Windows build, then package it with controls and installation instructions.
- [ ] Verify public access to the code, assets and working project. Keep access available through judging.
- [ ] Complete the English project description, methodology and explanation of each JetBrains tool used.
- [ ] Check usage rights for artwork, audio, trademarks and video material.
- [ ] Publish a public YouTube gameplay video under three minutes. Show a full run, score screen and clean reset.
- [ ] Finish the optional AI workflow story and provide its [direct public URL](https://github.com/Mikheil-Flammifer/Tombie/blob/main/AI_SHOWCASE.md).
- [ ] Select Category 3 on Devpost, verify every link and submit before the deadline.

The five equally weighted judging criteria are technological implementation, design, potential impact, quality of the idea and presentation. Reserve time to explain why a short, replayable maze fits an event booth.

## Proposed Git milestones

These are planned version labels. Create a tag only when its milestone has been verified.

| Version | Milestone |
| --- | --- |
| `v0.1.0` | First playable 3D maze |
| `v0.2.0` | Third-person movement, jumping and camera in a test corridor |
| `v0.3.0` | Maze and environment foundation |
| `v0.4.0` | Enemy AI and traps |
| `v0.5.0` | Vertical slice |
| `v0.6.0` | Complete first stage |
| `v0.7.0` | First complete second stage and any verified alternatives |
| `v0.8.0` | Feature-complete alpha |
| `v0.9.0` | Beta and testing |
| `v1.0.0` | Hackathon release |

## Next playtest decisions

1. **Movement** — check which running speed and jump distance feel natural in the test corridor.
2. **Camera** — decide how strongly the camera should realign after a turn.
3. **Visual direction** — compare lighting and character silhouettes in the same space before building more levels.
