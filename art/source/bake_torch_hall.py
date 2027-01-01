"""Rebuild the repeatable torch bay from torch_hall.blend in Blender 5.3.

Run Blender with the .blend as input and --background --python-exit-code 1
--python art/source/bake_torch_hall.py. An optional -- N sets a preview sample count.
"""
import sys
from pathlib import Path

import bpy

if not bpy.app.background:
    raise RuntimeError("Bake from a background Blender process to preserve the source paint")

scene = bpy.context.scene
if "--" in sys.argv:
    scene.cycles.samples = int(sys.argv[sys.argv.index("--") + 1])

hall = scene.objects["TorchHall"]
bpy.ops.object.select_all(action="DESELECT")
hall.select_set(True)
bpy.context.view_layer.objects.active = hall
hall.data = hall.data.copy()  # Leave the matching bays on either side intact.
mesh = hall.data
mesh.color_attributes.active_color = mesh.color_attributes["Torchlight"]
bpy.ops.object.bake(type="DIFFUSE", pass_filter={"DIRECT", "INDIRECT"})
light = mesh.color_attributes["Torchlight"].data
if not any(sample.color[0] > 0.1 for sample in light):
    raise RuntimeError("Torchlight bake produced no illumination")

# Keep the artist's paint in the source file. Pack the lit result only on export.
paint = mesh.color_attributes["Pigment"].data
for loop in mesh.loops:
    albedo = paint[loop.vertex_index].color
    irradiance = light[loop.index].color
    rgb = []
    for base, illumination, fill in zip(albedo, irradiance, (0.024, 0.039, 0.095)):
        radiance = base * (illumination + fill)
        rgb.append((radiance / (radiance + 0.44)) ** 0.5)
    light[loop.index].color = (*rgb, 1.0)

mesh.color_attributes.remove(mesh.color_attributes["Pigment"])
output = Path(bpy.data.filepath).parents[2] / "game/art/lighting/torch_hall.glb"
output.parent.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=str(output), export_format="GLB", use_selection=True,
    export_lights=False, export_animations=False, export_yup=True,
    export_vertex_color="ACTIVE", export_materials="NONE",
)
