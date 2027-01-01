# Tombie

A third-person maze escape for [Cloud9 × JetBrains, Category 3](https://cloud9.devpost.com/details/submission-specifics). Run through a vaulted crypt, collect three gold relics and reach the candlelit iron gate before the two-minute clock expires.

## Play the 3D maze

![The playable crypt maze with a hooded warden, the first relic and the route map](art/source/crypt_maze.png)

Open `project.godot` in [Godot 4.7.2 Standard](https://godotengine.org/download/archive/4.7.2-stable/) and press **F5**, or run `godot --path .` from the project root. The game assembles [Blender-built crypt modules](art/README.md#crypt-walls-and-wardens) from the maze grid and runs offline. Press **F3** to switch between standard and low-power lighting.

| Action | Keyboard and mouse | Gamepad |
| --- | --- | --- |
| Start running | Tap W or ↑ | Push the left stick forward or tap D-pad up |
| Steer | A / D or ← / → | Left stick or D-pad left / right |
| Look and turn | Mouse or IJKL | Right stick |
| Jump | Space | South button (A) |
| Restart | R | North button (Y) |
| Play again after a result | Enter | Start |

Steering or jumping also starts the run. Release the controls to keep running straight. There is no brake or reverse. The mouse or IJKL turns the view and running direction. Esc releases the mouse and a click captures it again.

Gold markers on the north-up map disappear as you collect relics. The white arrow shows the camera heading. Each relic earns 100 points. Escape adds 500 plus 10 per remaining second, rounded up. The results screen resets after eight seconds.

### Movement playground

Open [movement_playground.tscn](game/movement_playground.tscn) and press **F6**, or run `godot --path . res://game/movement_playground.tscn`. Tap W, turn right at the first bend, then left at the junction to reach both jump blocks and the narrow passage. The [course notes](docs/MOVEMENT_PLAYGROUND.md) explain the camera controls and playtest route. **F5** still starts the tomb.

### Trap run

Open [trap_trial.tscn](game/trap_trial.tscn) and press **F6**, or run `godot --path . res://game/trap_trial.tscn`. Tap W to start. Jump over the spikes, dodge or jump the pressure plate, then jump both gaps to reach the turquoise line. Use Space or the south button to jump and R or the north button to restart. [Trial notes](docs/TRAP_TRIAL.md) cover the timings, local view and handoff.

### Overhead maze

The earlier [overhead scene](game/main.tscn) remains playable with **F6** or `godot --path . res://game/main.tscn`. Use WASD or arrows to collect the three keys and escape through any gate. Skeletons, timed spikes and hearts currently belong to this scene.

## Development

The [game idea](docs/GAME_IDEA.md) records the current direction for the hackathon. The [two-person plan](docs/TWO_PERSON_PLAN.md) assigns branch ownership and integration steps. See also the [technical design](docs/TECHNICAL_DESIGN.md), older [roadmap](docs/ROADMAP.md), [phase checklist](docs/DEVELOPMENT_LAYERS.md) and earlier [game design](docs/GAME_DESIGN.md). The [bonus case study](AI_SHOWCASE.md) records how we used Codex through JetBrains Air in Rider to build and test the game.

## Automated checks

Run these from the project root. The first command imports the Blender exports on a fresh checkout. The [GitHub workflow](.github/workflows/godot.yml) runs the same suites on pushes and pull requests.

```sh
godot --headless --path . --editor --quit-after 240
godot --headless --path . --script res://tests/check.gd
godot --headless --path . --script res://tests/foundation.gd
godot --headless --path . --script res://tests/movement_playground.gd
godot --headless --path . --fixed-fps 60 --script res://tests/player_movement.gd
godot --headless --path . --fixed-fps 60 --script res://tests/camera_collision.gd
godot --headless --path . --fixed-fps 60 --script res://tests/playground_integration.gd
godot --headless --path . --fixed-fps 60 --script res://tests/skeleton_pursuit.gd
godot --headless --path . --fixed-fps 60 --script res://tests/trap_trial.gd
godot --headless --path . --fixed-fps 60 --script res://tests/tomb.gd
```

The suites cover 18 routes through the overhead maze, scene settings, the playground, movement, camera collision, pursuit, trap avoidance, falls, restart and a complete third-person escape.

[MIT license](LICENSE)
