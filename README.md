# Tombie

A two-minute 3D maze chase for the [Cloud9 × JetBrains hackathon](https://cloud9.devpost.com/details/submission-specifics), Category 3. The current build features **one maze** with an overhead camera. Each of the three gates ends the run and reveals a planned destination for stage two.

## Building the third-person game

Follow the [development roadmap](docs/ROADMAP.md) and [phase checklist](docs/DEVELOPMENT_LAYERS.md). Start with the [technical design](docs/TECHNICAL_DESIGN.md), then test running, jumping and camera control in a [3D corridor](docs/GAME_DESIGN.md#v02-playtest). The first goal is a 20–30 second chase with a trap, a gate, a score and a clean restart.

We are collecting verified examples of how Rider and JetBrains Air helped us build and test Tombie in the [bonus case study](AI_SHOWCASE.md).

## Play the 3D maze

1. Download [Godot Engine](https://godotengine.org/download/) Standard. The maze was tested with Godot 4.7.2 on Windows.
2. Clone the repository or extract the source ZIP. Import `project.godot` in Godot and press **F5**. With Godot on your PATH, you can also run `godot --path .` from the project directory.
3. Use **WASD** or **arrow keys** to move the mint-colored runner. The first direction starts the timer. Pick up all three gold keys, dodge skeletons and raised spikes, then enter any lit gate before time runs out.

A yellow warning means spikes are about to rise. The mint ring gives temporary protection after a hit or a key pickup. Keys earn 100 points each. Escaping adds 500 points plus 10 per remaining second and 100 per remaining heart.

Press **R** to restart or **Enter** after a run. The result screen resets after eight seconds. The game runs offline without accounts, external assets or GRID data.

## How it works

An angled orthographic camera looks down on a 3D dungeon. Pixel characters follow a two-dimensional grid, so the arrows correspond to the screen directions. Each time the runner reaches a tile, a breadth-first search maps distances for both skeletons. Fixed routes let booth visitors compare choices across runs.

Tombie was developed in JetBrains Rider with Codex through JetBrains Air.

## Check the first maze

Run `godot --headless --path . --script res://tests/check.gd` to exercise all three gates, pursuit, wall collision and timeout. The test tries six key orders per gate with traps and enemies active. It requires at least one successful route to each gate.

[MIT license](LICENSE)
