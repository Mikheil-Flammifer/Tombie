# Tombie development roadmap

- **Starting point** — December 30, 2026
- **Current build** — [First playable maze](https://github.com/Mikheil-Flammifer/Tombie/commit/71e298b)
- **Next milestone** — [v0.2 third-person foundation](GAME_DESIGN.md#v02-playtest), one runner and a chase camera in a 3D tomb corridor

The playable 2.5D prototype has one maze, two pursuing skeletons, timed spikes, three keys and three gates. Each gate ends the run. Keep this scene available as a reference while developing the new third-person version in a separate Godot scene.

## Third-person build order

Use the [3D game design](GAME_DESIGN.md) for proposed mechanics and tuning values. The steps below describe the order of implementation. The development phases that follow cover planning, review, testing and release.

| Step | Work | Ready to move on when… |
| --- | --- | --- |
| 1. Third-person foundation | Character, camera, collisions, jump, corridor, corner and junction | The player can turn and jump without losing sight of the landing area |
| 2. Visual direction | Polish one corridor with stone, torchlight and cool shadows | The runner, floor and exits are readable in motion |
| 3. Modular tomb | Build reusable floors, walls, bends, chambers and gates | Modules fit together and agree with the maze layout data |
| 4. Traps | Implement wall arrows triggered by a stone plate and opening pits | The player can anticipate, avoid and recover from each hazard |
| 5. Skeleton pursuit | Add navigation, attack warnings and trap interactions | A pursuer can follow the player around corners and react to traps |
| 6. First maze | Handcraft alternate routes and place hazards and exits | Each gate is reachable under pursuit |
| 7. Minimap and HUD | Show position, facing, routes, health, time and score | A newcomer can choose an exit and recover from a wrong turn |
| 8. Second locations | Connect each gate to its own challenge | Each branch can be completed within the shared two-minute limit |
| 9. Polish | Refine animation, audio, effects, camera and results | The full run is understandable even with the sound off |
| 10. Booth release | Verify reset, scores, performance, export and submission | A new player can start without staff intervention |

## Development overview

| Phase | Status | Completion milestone |
| --- | --- | --- |
| 1. Concept and vision | In progress | Agree on the player fantasy, audience and scope |
| 2. Game design | [First draft](GAME_DESIGN.md) | Validate the rules and success conditions in playtests |
| 3. Art direction | Planned | Choose a readable camera, character and environment style |
| 4. Technical architecture | Started | Establish clear boundaries between game systems |
| 5. Prototyping and grayboxing | First prototype playable | A newcomer can navigate, evade and escape |
| 6. Vertical slice | Planned | One polished 20–30 second section |
| 7. Full production | Planned | All routes playable from start to finish |
| 8. Polish and game feel | Planned | Feature-complete beta ready for testing |
| 9. Testing and optimization | Started with automated maze checks | Reliable repeated sessions on booth hardware |
| 10. Release and submission | Planned | Public build, video, documentation and Devpost entry |

## 1. Concept and vision

Tombie is a single-player arcade maze escape for PC, built in Godot with JetBrains Rider. A visitor at a busy event should be able to walk up, start moving and finish a run in two minutes or less.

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

### Scope

- **Essential for the full concept** — third-person movement, jumping, skeleton pursuit, pressure plates, opening pits, a route minimap, two or three exits to distinct second-stage locations, a shared two-minute timer, scoring, clear results and reliable reset.
- **High priority after the core works** — animations, environmental effects, original audio, offline leaderboard, difficulty progression and distinctive route mechanics.
- **Optional** — skins, procedural generation, additional enemy types, achievements, abilities and daily challenges.

Before expanding scope, decide who Tombie is, why the skeletons are pursuing the runner and what a player will remember about the escape. Capture those decisions in a planned `docs/GAME_VISION.md`.

## 2. Game design document

The [game design document](GAME_DESIGN.md) describes the planned third-person version. Keep the prototype measurements below as a baseline for comparing playtests.

### Player and controls

The current [game rules](../game/run.gd) provide a starting point for playtests.

| Parameter | Prototype value |
| --- | --- |
| Player speed | 4.6 tiles per second |
| Maximum health | 4 hearts |
| Damage per hit | 1 heart |
| Protection after damage | 3 seconds |
| Protection after collecting a key | At least 2.5 seconds |
| Time limit | 120 seconds |

Define how turns, acceleration, collision size, interactions and damage should feel. Test how early a player can press a direction before a corner. Evaluate whether a special ability would justify another control.

### Skeleton behavior

Both current pursuers use a shared distance map to chase the runner. Start with one well-tuned behavior. For future enemies, consider a cycle of patrol, detection, chase, attack and recovery. A skeleton that loses sight of the player could search before returning to patrol.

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
| Floor spikes, implemented | Yellow outline and exclamation mark | Damage while raised |
| Falling stones | Ground shadow | Damage or temporary blockage |
| Swinging blades | Visible swing path | Damage |
| Collapsing floor | Cracks | Route temporarily closes |
| Poison cloud | Visible particles | Slow movement |

### Route progression

The proposed first 3D maze is the Forgotten Tomb. The current prototype labels and their proposed destinations are shown together to keep the two versions clear.

| Current gate | Proposed 3D destination | Challenge | Difficulty |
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

The prototype awards 100 points per key, 500 for escaping, 10 per remaining second and 100 per remaining heart. When stage two exists, try a 250-point first-stage bonus, a 300-point damage-free bonus and a reward for harder routes. Check whether a skilled player can compete on each route before locking in the values.

## 3. Art direction and visual research

The prototype combines 3D geometry with pixel characters. The new direction is a stylized 3D tomb with expressive characters, warm torchlight and cool shadows. Use the following alternatives as visual references when comparing production effort.

| Approach | Strength | Estimated effort |
| --- | --- | --- |
| Stylized low-poly 3D | Lighting and depth | Medium |
| Pixel characters in 3D | Retro identity and clear silhouettes | Medium |
| Hand-painted 2.5D | Distinctive authored scenery | High |
| Voxel art | Consistent modeling workflow | Medium |
| Cartoon dungeon | Expressive, approachable characters | Medium |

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

## 4. Technical architecture

Keep game rules independently testable. The current project separates [session rules](../game/run.gd), [the dungeon](../game/dungeon.gd), [drawing and HUD](../game/hud.gd) and [input and scene coordination](../game/main.gd).

| System | Responsibility |
| --- | --- |
| Session | Game state, shared timer, victory, defeat and reset |
| Level | Load locations and preserve state across transitions |
| Player | Input, movement, collision and interaction |
| Enemy AI | Detection, pursuit and navigation |
| Traps | Warning, activation, damage and recovery |
| Camera | Framing, movement and visibility |
| Score | Points and bonuses |
| Audio | Music, cues and volume |
| UI | HUD, menus and results |
| Persistence | Local scores and settings |

The prototype goes from ready to playing, then to a result and reset. When adding stage transitions, preserve elapsed time and define what happens to health, keys and temporary protection. Decide whether pause and a separate menu are useful at a booth.

### Possible structure as the project grows

```text
Tombie/
├── assets/        characters, environments, materials, audio, effects, UI
├── scenes/        player, enemies, traps, levels, interface
├── scripts/       core, gameplay, AI, camera, systems
├── resources/     enemy definitions, level data, balancing
├── tests/
├── docs/
├── project.godot
├── README.md
├── AI_SHOWCASE.md
└── LICENSE
```

Introduce directories as systems need them. Continue using Godot for scenes, rendering and gameplay, Rider for development, JetBrains Air with Codex for implementation and tests, and GitHub for version history. Consider Blender if the art direction calls for modeled environments. Document architectural decisions in the planned `docs/TECHNICAL_DESIGN.md`.

## 5. Gameplay prototyping and grayboxing

Grayboxing means testing a space with simple geometry before investing in final art. Start with the [v0.2 corridor test](GAME_DESIGN.md#v02-playtest). Add traps and a pursuing skeleton in later steps.

- [ ] Test running speed, cornering, jumping, landing, wall contact and camera-relative movement.
- [ ] Compare camera angles, zoom, obstruction, depth and visibility of approaching enemies.
- [ ] Measure corridor widths, dead ends, alternate paths and time to each objective.
- [ ] Check that players can evade pursuit, recover from mistakes and avoid being trapped unfairly.
- [ ] Test trap warning duration, visibility, timing, damage and interactions with pursuers.
- [ ] Give a newcomer the controls without explaining the game. Observe whether they can find the objective, evade a skeleton, identify danger and explain a loss.

Advance when the first maze is enjoyable to navigate and new players understand how to improve on their next attempt.

## 6. Vertical slice

Build **one representative 20–30 second section** at near-final quality before creating more locations.

- [ ] One animated runner and one skeleton
- [ ] One readable trap, collectible and gate
- [ ] A small reusable environment kit with final lighting
- [ ] HUD, damage feedback and clear interaction cues
- [ ] Original sound effects and music if included

Review character scale, lighting, camera, performance and readability together. Record the approved direction so it can be repeated across the remaining levels.

## 7. Full game production

Start this phase after approving the vertical slice.

1. Finish the first maze and its route choices.
2. Build the three second-stage locations and connect them to their gates.
3. Complete enemies, traps, progression, session timing, scoring and win conditions.
4. Finish the start flow, HUD, results, local leaderboard, settings and restart.
5. Add footsteps, pursuit cues, trap sounds, pickups, gates, ambience and result audio.

**Alpha milestone** — all essential features are implemented and each route can be played from start to finish.

## 8. Polish and game feel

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

## 9. Testing and optimization

### Functional checks

Run the existing [maze checks](../tests/check.gd) from the repository root.

```sh
godot --headless --path . --script res://tests/check.gd
```

These checks cover the 2.5D prototype only. They try six key orders per gate with hazards enabled and cover pursuit, wall collision, idle time and timeout. Add separate checks for 3D movement, camera collision, trap recovery and minimap accuracy as those features arrive.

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

Use Godot's profiler to investigate CPU and GPU time, memory, draw calls, lighting, navigation, allocations and scene loading. Repeat the same test after each performance change.

## 10. Release and hackathon submission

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

For the bonus story, keep examples of decisions made in Rider and Air, unsuccessful experiments, before-and-after screenshots, test results and fixes. Distinguish human design decisions from AI-assisted implementation.

## Proposed development schedule

| Date | Focus |
| --- | --- |
| Dec 30, 2026 | Concept, planning and initial prototype |
| Dec 31 | Game design and art direction |
| Jan 1, 2027 | Camera and player movement |
| Jan 2 | Maze architecture and navigation |
| Jan 3 | Skeleton AI and traps |
| Jan 4 | Environment and character visuals |
| Jan 5 | Vertical slice review |
| Jan 6 | First-stage production |
| Jan 7 | Alternative second-stage locations |
| Jan 8 | Progression, scoring and leaderboard |
| Jan 9 | Audio, animation and polish |
| Jan 10 | Playtesting, optimization and fixes |
| Jan 11 | Release build, video and documentation |
| Jan 12 | Final verification and submission |

If time runs short, simplify environment variation and optional features first. Protect testing and submission time.

## Proposed Git milestones

These are planned version labels. Create a tag only when its milestone has been verified.

| Version | Milestone |
| --- | --- |
| `v0.1.0` | Initial playable prototype |
| `v0.2.0` | Third-person movement, jumping and camera in a test corridor |
| `v0.3.0` | Maze and environment foundation |
| `v0.4.0` | Enemy AI and traps |
| `v0.5.0` | Vertical slice |
| `v0.6.0` | Complete first stage |
| `v0.7.0` | Alternative second stages |
| `v0.8.0` | Feature-complete alpha |
| `v0.9.0` | Beta and testing |
| `v1.0.0` | Hackathon release |

For each task, define the objective, plan the smallest useful change, implement it, run automated checks, inspect the result in Godot, playtest, review the diff and update the relevant documentation before committing and pushing.

## Next playtest decisions

1. **Movement** — check which running speed and jump distance feel natural in the test corridor.
2. **Camera** — decide how strongly the camera should realign after a turn.
3. **Visual direction** — compare lighting and character silhouettes in the same space before building more levels.
