# Adventurer blockout

[Blender 5.3 source](source/adventurer_blockout.blend) · [Godot export](../game/art/adventurer_blockout.glb)

This original Tombie model uses procedural geometry and solid colours. It uses no third-party meshes, textures or fonts. The [project licence](../LICENSE) applies.

The figure is a static reference for proportions and costume. Both playable scenes still use the [animated adventurer](../game/player/adventurer.gd). The blockout has no skeleton, animation or collision.

- One Blender unit equals one metre. The origin is between the soles at floor height. Blender +Y maps to Godot −Z with the default glTF Y-up export.
- Godot measured 1.80 m tall, 0.90 m across the relaxed arms and 0.49 m deep including the pack. Use the runner's existing collision capsule for gameplay.
- The model contains 62 mesh parts and 2,244 triangles with no image textures. The separate parts support editing before rigging.
- Save the source under `art/source/` and export the scene as glTF Binary to `game/art/adventurer_blockout.glb`. The source directory contains `.gdignore` so Godot only imports the export. Check front and back colours and sole height after reimport.
