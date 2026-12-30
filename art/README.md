# Tombie models

## Adventurer blockout

[Blender 5.3 source](source/adventurer_blockout.blend) · [Godot export](../game/art/adventurer_blockout.glb)

This original Tombie model uses procedural geometry and solid colours. It uses no third-party meshes, textures or fonts. The [project licence](../LICENSE) applies.

The figure is a static reference for proportions and costume. Both playable scenes still use the [animated adventurer](../game/player/adventurer.gd). The blockout has no skeleton, animation or collision.

- One Blender unit equals one metre. The origin is between the soles at floor height. Blender +Y maps to Godot −Z with the default glTF Y-up export.
- Godot measured 1.80 m tall, 0.90 m across the relaxed arms and 0.49 m deep including the pack. Use the runner's existing collision capsule for gameplay.
- The model contains 62 mesh parts and 2,244 triangles with no image textures. The separate parts support editing before rigging.
- Save the source under `art/source/` and export the scene as glTF Binary to `game/art/adventurer_blockout.glb`. The source directory contains `.gdignore` so Godot only imports the export. Check front and back colours and sole height after reimport.

## Skeleton pursuer

[Blender 5.3 rig](source/skeleton.blend) · [Godot export](../game/art/skeleton.glb) · [Chase replay](../tests/chase_preview.tscn)

The skeleton and stone modules are original Tombie models made in Blender with solid materials. They use no third-party assets or texture images and share the [project licence](../LICENSE).

The guard has 4,840 triangles and a 15-bone armature with rigid weights. Rest height is 1.80 m. The feet define the origin. Blender +Y maps to Godot −Z. At 24 fps the in-place `Chase-loop` action spans frames 1–17 and the reaching `Catch` action spans frames 1–21. Export the armature and mesh together as GLB with all actions enabled and Y up. Godot imports looping `Chase` and one-shot `Catch`. The [pursuer](../game/enemies/skeleton_pursuer.gd) controls translation and scales the run cycle by actual speed. Its capsule is 1.80 m high with a 0.32 m radius.

## Trap models

[Blender 5.3 source](source/traps.blend) · [Godot exports](../game/art/traps/) · [Placement and tests](../docs/TRAP_TRIAL.md)

Original Tombie geometry and solid materials under the [project licence](../LICENSE). No third-party assets or image textures. The three assemblies are displayed side by side. For a selected-object GLB export, move the entire assembly to the centre by the offset below, preserve relative object positions and names, export with Y up and undo the move.

| Assembly | Blender X adjustment | Objects | Triangles |
| --- | ---: | --- | ---: |
| Spikes | +5.6 m | Sockets, SpikeLight, Teeth | 3,972 |
| Wall arrow | 0 m | Frame, Plate, ArrowLight, Launcher, Bolt | 812 |
| Pit | −5.6 m | Rim, RimLight | 260 |

The origin is on the walking surface. The bolt's origin is its tip. Godot moves the teeth, plate and bolt and animates the warning material on each instance. Keep their transforms intact.

## Modular tomb kit

[Blender 5.3 scene](source/tomb_kit.blend) · [Godot exports](../game/art/tomb_kit/)

Each object is one module. The Blender scene spaces them apart for inspection. For each export, select a module, temporarily zero its location, export selected objects as GLB with Y up, then restore its display position. Use unit scale throughout. Godot axes and placement follow Konstantine’s 5 m grid, 1.5 m rise and 0.30 m wall thickness.

| Module | Origin and placement in Godot | Triangles |
| --- | --- | ---: |
| `floor.glb` | Centre of the walkable surface. Extends ±2.5 m on X and Z, 0.30 m below. | 1,856 |
| `wall.glb` | Midpoint of the inside edge at floor height. Faces −Z. Back extends to Z = 0.30 m, ends at X = ±2.5 m. Vertical range is −1.5 to +5 m. | 1,904 |
| `corner.glb` | Centre of a floor cell. Two walls on the +X and +Z edges with an outer corner cap. Add a floor separately. Rotate in 90° increments. | 3,820 |
| `ramp.glb` | Horizontal cell centre at the lower floor elevation. Rises from Z = +2.5 m to Z = −2.5 m. Place it 1.5 m below the layout's higher cell centre. Rotate around Y to face uphill. | 1,856 |

These are visual meshes. Keep the level's World colliders and replace only the box visuals. For a wall place the pivot on the cell boundary, 2.5 m from the centre. For a ramp the centre of the walking surface is 0.75 m above its pivot. Avoid rotating the mesh into the slope twice. The [test lane](../tests/chase_preview.gd) shows the placement and independent box colliders. Maze integration and performance on the booth hardware still need review.
