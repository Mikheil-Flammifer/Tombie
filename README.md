# Tombie

A third-person maze escape for [Cloud9 × JetBrains, Category 3](https://cloud9.devpost.com/details/submission-specifics). Run through a torchlit stone maze, collect three gold relics and reach the turquoise gate before the two-minute clock expires.

## Play the 3D maze

Open `project.godot` in [Godot 4.7.2 Standard](https://godotengine.org/download/archive/4.7.2-stable/) and press **F5**, or run `godot --path .` from the project root. The demo runs offline and generates the adventurer and tomb geometry in Godot.

| Control | Action |
| --- | --- |
| WASD or arrow keys | Run relative to the camera |
| Mouse or IJKL | Look around |
| Space | Jump |
| Esc / click | Release / recapture the mouse |
| R | Restart |
| Enter on the results screen | Play again |

The timer starts with movement or a jump. Gold markers on the north-up map disappear as you collect relics. The white arrow shows the camera heading. Each relic earns 100 points. Escape adds 500 plus 10 per remaining second, rounded up. The results screen resets after eight seconds.

### Overhead maze

The earlier [overhead scene](game/main.tscn) remains playable with **F6** or `godot --path . res://game/main.tscn`. Use WASD or arrows to collect the three keys and escape through any gate. Skeletons, timed spikes and hearts currently belong to this scene.

## Development

The [game idea](docs/GAME_IDEA.md) records the current direction for the hackathon and takes precedence over older plans where they differ. See also the [technical design](docs/TECHNICAL_DESIGN.md), [roadmap](docs/ROADMAP.md), [phase checklist](docs/DEVELOPMENT_LAYERS.md) and earlier [game design](docs/GAME_DESIGN.md). The [bonus case study](AI_SHOWCASE.md) records how we used Codex through JetBrains Air in Rider to build and test the game.

## Automated checks

Run these from the project root. The [GitHub workflow](.github/workflows/godot.yml) runs the same suites on pushes and pull requests.

```sh
godot --headless --path . --script res://tests/check.gd
godot --headless --path . --script res://tests/foundation.gd
godot --headless --path . --script res://tests/movement_playground.gd
godot --headless --path . --fixed-fps 60 --script res://tests/tomb.gd
```

The first suite tries 18 routes through the overhead maze. The second checks controls, collision layers, player triggers and the original scene. The playground suite checks its generated collision geometry. The final suite loads the default scene, jumps, runs into a wall, checks the camera and plays a complete escape through both relic branches.

[MIT license](LICENSE)
