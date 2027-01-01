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

## Tomb props

![Jackal and falcon guardians, two sarcophagi and three sets of bones in the Godot gallery](source/tomb_props/gallery.png)

Open the [gallery](../tests/prop_gallery.tscn) in Godot and press **F6**. Keys **1–7** isolate each prop. Drag with the left mouse button to turn it, scroll to zoom, press **0** for the full collection and **H** to toggle help. The warm lights, dust and contact shadows belong to the preview. The playable maze is unchanged.

Each [prop scene](../game/props/) has a `Node3D` root and one `Visual` child with the [imported model](../game/art/tomb_props/). Use the scene when placing props later so the mesh can be replaced independently. These are static decorations with no collision, triggers or movement scripts.

| Key | Prop | Width × height × depth (m) | Triangles |
| --- | --- | --- | ---: |
| 1 | [Jackal guardian](source/tomb_props/jackal_guardian.blend) | 1.56 × 3.60 × 1.12 | 31,906 |
| 2 | [Falcon guardian](source/tomb_props/falcon_guardian.blend) | 1.38 × 3.46 × 1.04 | 31,962 |
| 3 | [Sun sarcophagus](source/tomb_props/sun_sarcophagus.blend) | 0.94 × 2.38 × 0.80 | 17,914 |
| 4 | [Broken sarcophagus](source/tomb_props/broken_sarcophagus.blend) | 1.09 × 2.38 × 0.84 | 18,398 |
| 5 | [Bone scatter](source/tomb_props/bone_scatter.blend) | 0.84 × 0.08 × 0.73 | 5,552 |
| 6 | [Buried ribs](source/tomb_props/buried_ribs.blend) | 0.83 × 0.25 × 0.97 | 8,670 |
| 7 | [Fallen sentinel](source/tomb_props/fallen_sentinel.blend) | 1.53 × 0.24 × 1.66 | 21,860 |

### Placement and editing

- All pivots are at floor height. Statues stand on the centre of their plinth. The staff projects to one side. Both sarcophagi face Godot −Z and have their backs at Z = 0. The broken lid rests at an angle.
- The low scatter is for occasional use underfoot. The full skeleton and rib cage are taller. Leave clear space around pressure plates, trap warnings and jump landings when planning the layout.
- The original Blender 5.3 sources use metres and face +Y. Export each file as GLB with Y up and the active `Pigment` vertex colours. The colours include baked shading. Keep the `Carved stone` material name and the Godot import mapping to [painted stone](../game/art/tomb_props/carved_stone.tres) to display them.
- After import run `godot --headless --path . --script res://tests/tomb_props.gd` to check scale, pivots, paint and preview selection. Profile repeated instances before deciding how many to place in the maze.

## Underground lighting

Press **F5** to play the crypt maze and **F3** to toggle low-power lighting. For a close look at individual props, open [LightingPreview](../tests/lighting_preview.tscn) and press **F6**. Move with WASD, jump with Space and restart with R. In the preview **L** switches quality and **H** hides the controls. Both scenes use the muted slate tunic and rust scarf.

![A vaulted crypt with hooded wardens, iron braziers and a candlelit gate](source/torch_hall.png)

### Reusing the light rig

- Each [torch bay](../game/lighting/torch_bay.tscn) spans 5 m along Z. Its pivot is the centre of the floor. Rotate alternate bays by 180° for the baked pattern. Supply separate floor and wall collisions. The iron brazier faces into the corridor from the left wall at the default orientation.
- One mesh surface carries the stonework and its direct and bounced torchlight. The in-game flame uses one additive quad. An unshadowed point light affects nearby objects and fades between 6 m and 9 m from the camera. The vertex colours keep the distant torchlight visible.
- Use one [underground light rig](../game/lighting/underground_lighting.tscn) per view. Call `bind_actor()` after the character creates its meshes, then `follow(feet, floor_y)` as it moves. Keep just one active WorldEnvironment. The rig supplies cool ambient fill, a warm key spotlight, a soft rim, distance fog and reduced saturation. There is no sun. Additive flames skip fog to keep the edges of the quads invisible.
- Reserve visual layer 2 for the runner. Only that layer casts a live shadow or receives the rim. Layer 3 receives the guardian accents. The layers are independent of physics. The example uses one 512 × 512 positional shadow atlas, and the props have soft contact shadows.

### Crypt walls and wardens

The [main maze](../game/levels/tomb.gd) scales the 5 m kit horizontally onto its 5.4 m grid. A straight bay has two permanent side walls. Turns, junctions and ends use an open [crossing](../game/lighting/crypt_crossing.tscn) with a separate [torch wall](../game/lighting/torch_wall.tscn) on each blocked edge. The wall faces inward from local −X. The north wall of the exit cell holds the gate. The [crossing source](source/crypt_crossing.blend) includes both the vault and the wall for baking.

The [vaulted bay](../game/art/lighting/torch_hall.glb) contains 30,372 triangles. Arched recesses, stone piers and ivy frame an open central lane. The [iron gate](../game/lighting/sanctuary_wall.tscn) closes a 5 m passage with 11,268 triangles in the wall mesh and six small candle quads. Face its local −Z into the corridor.

Both pieces share a [stone material](../game/lighting/baked_stone.tres) and a single 768 × 768 [detail texture](../game/art/lighting/sandstone.png). Keep the texture in linear colour space with mipmaps enabled. Red stores grain and cavity shading. Green and blue store surface slopes. The shader offsets the pattern between bays and reduces its strength on the floor to keep the path clear.

The [hooded warden](../game/props/warden.tscn) is a separate decoration with 15,984 triangles. Its pivot is the centre of the plinth at floor height. The [Blender model](source/tomb_props/warden.blend) faces +Y and exports facing −Z in Godot. Export the selected mesh as GLB with Y up, active `Pigment` vertex colours and the `Weathering` UV layer. The [limestone shader](../game/lighting/limestone.gdshader) adds grain to the baked creases. Place the blocker and contact shadow with the statue. The earlier animal guardians and sarcophagi remain available in the prop gallery.

### Rebuilding the light bake

The [Blender 5.3 source](source/torch_hall.blend) includes linked neighbouring bays to capture light across both seams. The [bake script](source/bake_torch_hall.py) projects the stone UVs and uses CPU Cycles with three diffuse bounces. It combines the lighting with vertex paint and exports both meshes without lightmap textures. After moving the brazier, update the flame and point light in the Godot bay and rebake. Run the first command only when changing the [sandstone generator](source/sandstone.py).

```sh
blender --background --factory-startup --python-exit-code 1 --python art/source/sandstone.py
blender --background art/source/torch_hall.blend --python-exit-code 1 --python art/source/bake_torch_hall.py
blender --background art/source/crypt_crossing.blend --python-exit-code 1 --python art/source/bake_torch_hall.py
godot --headless --path . --editor --quit-after 240
godot --headless --path . --fixed-fps 60 --script res://tests/underground_lighting.gd
```

### Comparing quality modes

```sh
godot --path . --disable-vsync --fixed-fps 60 --script res://tests/lighting_profile.gd
```

The profile repeats the same two-jump run with a fixed simulation step. It times rendered frames using the wall clock, discards a warm-up run per pass and measures 200 frames. Local results below are the median of three runs per mode on a GeForce MX330 (2 GB), Godot 4.7.2 Compatibility, 1280 × 800 viewport, VSync off.

| Mode | 3D resolution | Runner shadows | Median of mean frame times | Peak draw calls |
| --- | --- | --- | ---: | ---: |
| Standard | 1280 × 800, 2× MSAA | Dynamic and contact | 3.97 ms | 149 |
| Low power | 1024 × 640, no MSAA | Contact | 3.51 ms | 88 |

The 2D controls keep full resolution in both modes. Individual run times overlapped. These measurements cover the preview alone. Repeat the profile on the booth PC.

The integrated maze also completed the [three-relic route](../tests/tomb.gd) with graphics enabled on the same MX330. With VSync off and a fixed 60 Hz simulation, one run per mode measured 3.86 ms median and 5.51 ms at the 95th percentile in standard mode, and 3.32 ms median and 4.80 ms at the 95th percentile in low-power mode. Each sample covered 2,347 frames after warm-up.
