"""Bake torch_hall.blend or crypt_crossing.blend in Blender 5.3.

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

out = Path(bpy.data.filepath).parents[2] / "game/art/lighting"
out.mkdir(parents=True, exist_ok=True)


def bake_object(hall, filename):
    bpy.ops.object.select_all(action="DESELECT")
    hall.select_set(True)
    bpy.context.view_layer.objects.active = hall
    hall.data = hall.data.copy()  # Leave the matching bays on either side intact.
    mesh = hall.data
    mesh.color_attributes.active_color = mesh.color_attributes["Torchlight"]
    # Stable planar UVs keep the fine stone features aligned across each face.
    uv = mesh.uv_layers.get("Stone") or mesh.uv_layers.new(name="Stone")
    for face in mesh.polygons:
        axis = max(range(3), key=lambda i: abs(face.normal[i]))
        for index in face.loop_indices:
            pos = mesh.vertices[mesh.loops[index].vertex_index].co
            u = pos.y if axis == 0 else pos.x
            v = pos.y if axis == 2 else pos.z
            uv.data[index].uv = (u / 2.7, v / 2.7)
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
        for base, illumination, fill in zip(albedo, irradiance, (0.032, 0.043, 0.057)):
            radiance = base * (illumination + fill)
            rgb.append((radiance / (radiance + 0.44)) ** 0.5)
        light[loop.index].color = (*rgb, 1.0)

    mesh.color_attributes.remove(mesh.color_attributes["Pigment"])
    offset = hall.location.copy()
    hall.location = (0, 0, 0)
    bpy.context.view_layer.update()
    bpy.ops.export_scene.gltf(
        filepath=str(out / filename), export_format="GLB", use_selection=True,
        export_lights=False, export_animations=False, export_yup=True,
        export_vertex_color="ACTIVE", export_materials="NONE",
    )
    hall.location = offset


if "CryptCrossing" in scene.objects:
    bake_object(scene.objects["CryptCrossing"], "crypt_crossing.glb")
    bake_object(scene.objects["TorchWall"], "torch_wall.glb")
else:
    bake_object(scene.objects["TorchHall"], "torch_hall.glb")
    bake_object(scene.objects["Sanctuary"], "sanctuary.glb")
