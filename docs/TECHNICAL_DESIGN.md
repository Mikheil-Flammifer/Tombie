# Tombie technical design

[The default scene](../game/tomb.tscn) is the third-person maze. The [overhead maze](../game/main.tscn) stays independently runnable. Its grid rules and the third-person physics controller use the same named movement actions.

## Who owns what

| Object | Responsibility |
| --- | --- |
| [Tomb](../game/tomb.gd) | Connects pickups, processes input, advances the run and resets for the next player |
| [EscapeRun](../game/core/escape_run.gd) | Owns the clock, relic count, score and terminal outcome without depending on a scene tree |
| [Maze](../game/levels/tomb.gd) | Assembles crypt bays and crossings, collision, occluders, spawn, relic locations and gate |
| [Underground lighting](../game/lighting/underground_lighting.gd) | Shares the environment, actor lighting, shadow budget and low-power mode between the main maze and corridor preview |
| [Runner](../game/player/runner.gd) | Moves and animates the character, applies gravity and supports the tomb's optional camera |
| [MovementPlayground](../game/movement_playground.gd) | Owns input, spawn, restart and the link between the runner and the [camera rig](../game/camera/README.md) |
| [Adventurer](../game/player/adventurer.gd) | Builds and animates the human model independently of its collision capsule |
| [PlayerTrigger](../game/interactables/player_trigger.tscn) | Detects players and emits the built-in body entry signal |
| [Relic](../game/interactables/relic.gd) | Animates the crystal and its local light |
| [HUD](../game/ui/tomb_hud.gd) | Reads time, score, objectives and the maze layout to draw the map and results |

## Typed GDScript conventions

- Follow [EditorConfig](../.editorconfig) for UTF-8, LF and tab indentation. Use `snake_case` for files, methods and fields, `PascalCase` for nodes and types, and `UPPER_SNAKE_CASE` for constants. Prefix internal members with `_`.
- Annotate parameters, signals and return types, including `-> void`. Use `:=` when the compiler knows the type. Type arrays and dictionaries at their declaration. Convert dynamic values at the boundary where they enter gameplay code.
- [Project settings](../project.godot) treat untyped declarations as errors. Run all scenes affected by a script change. The rules suite alone cannot catch a HUD parse error.
- Keep physics in `_physics_process`, presentation in `_process` or `_draw` and discrete input in event handlers. Use seconds, metres and radians. Pass elapsed time to rules explicitly.

## Reusable scenes

Keep the root node, scene and script named for the feature. Place its private children underneath it. Give the root a small typed API and let the parent supply dependencies. A reusable scene should work without absolute tree paths or assumptions about siblings.

The [runner body](../game/player/runner_body.tscn) owns its collider and replaceable animated model. The [tomb runner](../game/player/runner.tscn) inherits the body and adds a camera on a spring arm. The playground pairs the body with one independent camera rig.

To add a pickup, instance `player_trigger.tscn`, size its scene-local shape, attach a visual child and connect `body_entered` in the parent. The trigger can also serve a pressure plate. Shared mesh data may be reused while mutable shapes and timers belong to each instance.

### Input actions

| Input Map | Default keys |
| --- | --- |
| `move_forward`, `move_back`, `move_left`, `move_right` | W/S/A/D and arrows |
| `look_up`, `look_down`, `look_left`, `look_right` | I/K/J/L or right stick |
| `jump`, `restart`, `play_again` | Space, R, Enter |
| `ui_cancel` | Esc |

Mouse motion supplies continuous camera deltas. The overhead scene keeps the most recently pressed direction. The third-person scene starts on forward, steering or jump. It ignores reverse. The left stick and D-pad share the directional actions. See the [control table](../README.md#play-the-3d-maze) for gamepad buttons.

### Using the runner in the movement course

Put the body's origin at floor height on a World collider. Pass a parent-local position and yaw in radians to `reset_at(spawn, yaw)`. The default yaw is zero. Reset an external rig with `rig.reset_view(runner.global_rotation.y)` after positioning the body. Call one movement method per physics tick.

- `run_forward(steer, jump, delta)` drives the current game. Pass a steering value from −1 (left) to +1 (right) and a jump press for one tick. Zero steering keeps the runner moving at 6 m/s. The runner turns its heading and the current camera follows.
- `move(input, jump, delta, camera_yaw)` rotates a two-axis input by the supplied world yaw in radians, defaulting to the runner’s heading. The [playground](../game/movement_playground.gd) supplies `rig.get_horizontal_yaw()` and passes `Vector2.UP` for nonstop running or `Vector2.ZERO` while waiting to start. Only the parent forwards mouse and stick input to the rig.

The runner accepts a jump for 100 ms after stepping off a ledge and remembers a press for 120 ms before landing. At 60 physics ticks per second the [movement test](../tests/player_movement.gd) measured 1.26 m of height and 4.10 m of forward travel on level ground at full speed. Allow extra clearance when placing obstacles.

### 3D collision layers

| Layer | Name | Mask and usage |
| --- | --- | --- |
| 1 | World | Static stone and floors. The camera spring arm queries this layer. |
| 2 | Player | Runner collides with World. |
| 3 | Enemies | Reserved for pursuers. Player pickups ignore this layer. |
| 4 | Triggers | PlayerTrigger monitors Player without blocking movement. |
| 5 | Projectiles | Reserved for future traps. |

## Composition and communication

- Use typed GDScript. Keep related scripts and scenes together under `game/player/`, `game/camera/`, `game/enemies/`, `game/traps/`, `game/interactables/`, `game/levels/` and `game/ui/` as needed.
- Keep testable run rules in `game/core/` and local persistence in `game/systems/`. Move shared behavior into `game/components/` once two actors need it. A skeleton can reuse health without inheriting the player's input or jumping logic.
- Use Godot Resources for tuning values and layout definitions in `resources/`. Keep mutable state per instance. Store models, textures, animation and audio in `assets/`.
- Let the parent supply references and connect signals. Call a method for a request with one recipient. Emit a signal for an event that several listeners may observe. Keep the HUD read-only.
- Start with simple state enums. Introduce interchangeable pursuit strategies or a spawn factory when real variants need them. Profile projectile creation before adding a pool.

### Example — taking an arrow hit

1. The launcher fires after its warning. An arrow asks the hit actor's health component to apply damage.
2. `Health.try_damage(1)` rejects the hit during protection. Otherwise it subtracts one heart, starts protection and emits `health_changed`.
3. The HUD updates the hearts and the character plays hit feedback. If health reaches zero, `depleted` triggers the run's defeat through the scene wiring.
4. Test three overlapping arrows. The runner should lose one heart and become vulnerable again after protection expires.

## States and lifetime

| System | Planned transitions |
| --- | --- |
| Run | Ready → Playing → Result → fresh Ready |
| Trap | Idle → Warning → Active → Recovery → Idle |
| Skeleton | Idle → Chase → Wind-up → Attack → Recovery → Chase |

The clock starts on movement or jump. The current gate ends the run once all relics are collected. Timeout and escape freeze scoring. Restart creates a fresh run, restores pickups and resets the runner and camera. A held movement key must be released before the next run. When adding a second stage, carry the same run between levels and award the escape bonus only at the final gate.

## Testing and version control

1. Use a focused branch for a feature or fix. Define an observable acceptance check and add a regression test when fixing a defect.
2. Run the [headless suites](../README.md#automated-checks). Use fixed physics steps for route tests. Verify visual changes with F5, including wall clearance, jumping and restart. Use F6 for the original maze.
3. Review `git status --short`, `git diff` and `git diff --cached --check`. Commit scripts with their Godot-generated `.gd.uid` files, scenes, related tests and relevant documentation. Keep caches, credentials and local builds out of Git.
4. Give each commit one clear purpose. Record the test outcome in the change description. Check the [workflow](../.github/workflows/godot.yml) after pushing and tag only verified [milestones](ROADMAP.md#proposed-git-milestones). Capture useful JetBrains workflow evidence in the [case study](../AI_SHOWCASE.md).
