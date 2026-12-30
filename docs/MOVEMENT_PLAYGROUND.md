# Movement playground

`game/levels/movement_test.tscn` is an environment-only scene for developing the nonstop runner and camera together. It does not change the main game or include a runner, camera, traps or objectives. The simple colored blocks are collision-testing geometry, not final artwork.

The scene builds its geometry when it enters the scene tree. It contains a 5 m wide corridor with 5 m walls, a right-angle bend and a T-junction, an open area, two jump blocks (0.6 m and 0.8 m high), and a 2 m narrow passage. All geometry uses the World collision layer (layer 1). `Spawn` is a `Marker3D` at floor level; its default forward direction is Godot's -Z. The first corridor from the marker runs along +X, so integration must set the runner's initial facing along +X.

To integrate, instance this scene, wait until it is ready, then place the runner at `MovementTest/Spawn` and set its facing. Add the camera separately according to the shared architecture. The playground makes no assumptions about the runner's node structure or input API. The existing runner has its own camera; remove or disable that camera only as part of the agreed integration work.

In Godot, the generated boxes appear when the scene runs, rather than in the editor viewport. After integration, test collision at each wall and obstacle, clearing both blocks at running speed, turning at the bend and junction, passage clearance, and camera visibility and recovery. Jump clearance depends on running speed and controller behavior, so the block heights are starting values rather than verified results.

Once Godot is available, run `godot --headless --path . --script res://tests/movement_playground.gd` from the project root. The check loads the environment and probes the floor, a wall, clear corridor, jump block and narrow passage. The GitHub Actions workflow also runs it. This automated check does not replace testing the runner and camera in the editor.
