# Tombie technical design

Tombie is a 3D game. The [current scene](../game/main.tscn) uses an overhead camera. The [run script](../game/run.gd) combines grid movement, pursuit, trap timing and scoring. As we add [third-person controls](ROADMAP.md#third-person-build-order), move these responsibilities into focused objects and adapt the tests alongside them.

## Who owns what

| Object | Owns | Example of its public API |
| --- | --- | --- |
| `Game` | Scene wiring, stage replacement, restart and handoff | `restart()`, `load_stage(gate_id)` |
| `RunSession` | Run phase, shared clock, score, selected gate and final result | `start()`, `advance(delta)`, `finish(outcome)` |
| `Health` | Hearts and temporary protection for one actor | `try_damage(amount)`, `depleted` |
| `Player` | Camera-relative movement, jumping and the current stage's safe landing point | `return_to_safety()` |
| `CameraRig` | Orbit, alignment and obstruction handling | `reset_view()` |
| `Skeleton` | Pursuit, attack timing and response to hazards | `stun(duration)` |
| `ArrowTrap`, `OpeningFloor` | Trigger, warning, active effect and recovery | `trigger()` |
| `Level` | Stage layout, spawn points, passage changes and gate identities | `gate_entered(gate_id)`, `passage_changed` |
| `HUD`, `Minimap` | Presentation of run, actor and layout data | `show_result(result)` |
| `LocalScores` | Personal best and offline leaderboard across runs | `record(result)` |

Add each object when its feature arrives. Begin with a player scene, camera rig and test corridor. Keep the player and its health alive across stage changes. Replace the level, reset the safe point to the new spawn and clear movement on arrival.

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

Start the 120-second clock on the first movement input. A first-stage gate selects a destination while the run remains in Playing. Preserve time, score, hearts and remaining protection. Only the final escape, zero hearts or timeout can finish a run. Accept the first result once and ignore later events. Save the score once.

On manual restart or automatic handoff, create a fresh run and reset the player, level, camera and input. Discard pending attacks, trap timers and old scene connections. Keep local high scores. Test a restart during a warning and a player handoff while a movement key is held.

## First scene and tests

1. Define input actions for movement, jump, camera control and restart. Name collision layers for the world, player, enemies, triggers and projectiles. Check that triggers detect the runner without blocking movement and the camera retracts at walls.
2. Use `CharacterBody3D` for the runner and a separate visual model. Run physics movement in `_physics_process`. Mount the camera on a spring arm and compare the [two steering options](GAME_DESIGN.md#controls-to-try).
3. Test rules with explicit time steps under `tests/`. Cover idle time, damage protection, stage carryover, a single result and fresh restart. Add scene tests for collision, passage changes and stage replacement as those systems arrive.
4. Verify camera visibility, warning readability and control feel in a rendered playtest. Record the result against the [phase checklist](DEVELOPMENT_LAYERS.md).
