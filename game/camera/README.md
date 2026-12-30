# Camera rig integration

`camera_rig.tscn` is an independent third-person camera. It does not move the runner, capture the mouse or read input actions. The integration scene should:

1. Instance the rig and assign its `target` to the runner. Add the rig to the scene tree and call `reset_view(initial_world_yaw)` after assigning the target or teleporting it. This snaps the follow position and resets pitch and collision recovery.
2. Forward captured mouse motion once to `apply_mouse_look(event.screen_relative)`. Forward the normalized right-stick or other look vector once per physics tick to `apply_stick_look(look, delta)`; add input bindings in the shared integration work.
3. Use `get_horizontal_yaw()` when supplying camera-relative movement. This returns the smoothed **world** yaw in radians, not the unsmoothed look target. Decide together how looking and automatic running interact before wiring it into the runner.
4. Ensure this rig's camera is current and the runner's existing camera is disabled during integration. The existing runner currently references its own pivot and arm, so leave those nodes intact until the runner interface is updated.

The rig follows a point 1.6 m above its target, with tunable follow and rotation smoothing, mouse/stick sensitivity and pitch limits. The spring arm collides with world layer 1 and uses a sphere for clearance. It contracts on collision and grows back gradually; this does not by itself guarantee visibility around every corner. Playtest camera positioning and abrupt turns with the integrated runner.

Run the isolated checks with `godot --headless --path . --fixed-fps 60 --script res://tests/camera_collision.gd`. They cover following, look inputs, pitch limits, a wall and recovery. Controller hardware, real camera visibility and full-scene behavior still need manual testing.
