"""
Alpine Rush — connected CGI snowboarder (Blender 3.0 skin mesh).

Usage:
  blender --background --python create_rider.py

Exports:
  ../godot/assets/models/rider.glb
  ../export/rider_preview.png
"""

import math
import os

import bpy
from mathutils import Euler, Vector

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(SCRIPT_DIR)
OUT_GLB = os.path.join(ROOT, "godot", "assets", "models", "rider.glb")
OUT_PREVIEW = os.path.join(ROOT, "export", "rider_preview.png")
TEX_DIR = os.path.join(ROOT, "godot", "assets", "textures")


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for block in list(bpy.data.meshes):
        bpy.data.meshes.remove(block)
    for block in list(bpy.data.materials):
        bpy.data.materials.remove(block)
    for block in list(bpy.data.images):
        bpy.data.images.remove(block)


def tex_mat(name, filename, roughness=0.55, metallic=0.0, specular=0.45, clearcoat=0.0, tint=None):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    path = os.path.join(TEX_DIR, filename)
    if os.path.isfile(path):
        img = bpy.data.images.load(path)
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = img
        tex.location = (-500, 200)
        if tint:
            mix = nt.nodes.new("ShaderNodeMixRGB")
            mix.blend_type = "MULTIPLY"
            mix.inputs["Fac"].default_value = 0.35
            mix.inputs["Color2"].default_value = tint
            mix.location = (-220, 200)
            nt.links.new(tex.outputs["Color"], mix.inputs["Color1"])
            nt.links.new(mix.outputs["Color"], bsdf.inputs["Base Color"])
        else:
            nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    else:
        bsdf.inputs["Base Color"].default_value = (0.2, 0.35, 0.7, 1)
    bsdf.inputs["Roughness"].default_value = roughness
    if "Metallic" in bsdf.inputs:
        bsdf.inputs["Metallic"].default_value = metallic
    if "Specular" in bsdf.inputs:
        bsdf.inputs["Specular"].default_value = specular
    if "Clearcoat" in bsdf.inputs:
        bsdf.inputs["Clearcoat"].default_value = clearcoat
    return mat


def color_mat(name, rgba, roughness=0.4, metallic=0.0, specular=0.5):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = rgba
    bsdf.inputs["Roughness"].default_value = roughness
    if "Metallic" in bsdf.inputs:
        bsdf.inputs["Metallic"].default_value = metallic
    if "Specular" in bsdf.inputs:
        bsdf.inputs["Specular"].default_value = specular
    return mat


def assign(obj, mat):
    obj.data.materials.clear()
    obj.data.materials.append(mat)


def apply_mods(obj):
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    for mod in list(obj.modifiers):
        bpy.ops.object.modifier_apply(modifier=mod.name)
    obj.select_set(False)


# ---------------------------------------------------------------------------
# Connected body via Skin modifier — one mesh, no floating parts
# Joints already placed in a crouched snowboard stance.
# Blender: Z up, -Y downhill (glTF -> Godot +Z).
# ---------------------------------------------------------------------------
JOINTS = [
    # name,            x,      y,      z,     rx,    ry
    ("hips",         0.00,  0.02,  0.62,   0.13,  0.11),
    ("spine",        0.00, -0.01,  0.82,   0.12,  0.11),
    ("chest",        0.00, -0.04,  1.05,   0.16,  0.13),
    ("neck",         0.00, -0.02,  1.24,   0.055, 0.055),
    ("head",         0.00,  0.01,  1.40,   0.11,  0.12),
    ("l_shoulder",  -0.20, -0.05,  1.10,   0.07,  0.07),
    ("l_elbow",     -0.36,  0.02,  0.92,   0.055, 0.055),
    ("l_wrist",     -0.44,  0.12,  0.76,   0.045, 0.045),
    ("l_hand",      -0.48,  0.16,  0.70,   0.05,  0.045),
    ("r_shoulder",   0.20, -0.05,  1.10,   0.07,  0.07),
    ("r_elbow",      0.36,  0.02,  0.92,   0.055, 0.055),
    ("r_wrist",      0.44,  0.12,  0.76,   0.045, 0.045),
    ("r_hand",       0.48,  0.16,  0.70,   0.05,  0.045),
    ("l_hip",       -0.09,  0.04,  0.58,   0.08,  0.08),
    ("l_knee",      -0.10,  0.16,  0.34,   0.065, 0.065),
    ("l_ankle",     -0.08,  0.12,  0.13,   0.05,  0.05),
    ("l_toe",       -0.08,  0.24,  0.11,   0.045, 0.04),
    ("r_hip",        0.09,  0.00,  0.58,   0.08,  0.08),
    ("r_knee",       0.10,  0.12,  0.34,   0.065, 0.065),
    ("r_ankle",      0.08, -0.08,  0.13,   0.05,  0.05),
    ("r_toe",        0.08,  0.04,  0.11,   0.045, 0.04),
]

EDGES = [
    ("hips", "spine"),
    ("spine", "chest"),
    ("chest", "neck"),
    ("neck", "head"),
    ("chest", "l_shoulder"),
    ("l_shoulder", "l_elbow"),
    ("l_elbow", "l_wrist"),
    ("l_wrist", "l_hand"),
    ("chest", "r_shoulder"),
    ("r_shoulder", "r_elbow"),
    ("r_elbow", "r_wrist"),
    ("r_wrist", "r_hand"),
    ("hips", "l_hip"),
    ("l_hip", "l_knee"),
    ("l_knee", "l_ankle"),
    ("l_ankle", "l_toe"),
    ("hips", "r_hip"),
    ("r_hip", "r_knee"),
    ("r_knee", "r_ankle"),
    ("r_ankle", "r_toe"),
]


def _add_ball(mb, x, y, z, radius, stiffness=2.0):
    el = mb.elements.new(type="BALL")
    el.co = (x, y, z)
    el.radius = radius
    el.stiffness = stiffness
    return el


def _add_capsule(mb, x, y, z, radius, length, stiffness=2.0):
    el = mb.elements.new(type="CAPSULE")
    el.co = (x, y, z)
    el.radius = radius
    el.stiffness = stiffness
    el.size_x = length
    return el


def build_skin_body():
    bpy.ops.object.metaball_add(type="BALL", radius=0.18, location=(0.0, 0.0, 0.0))
    obj = bpy.context.active_object
    obj.name = "RiderBody"
    mb = obj.data
    mb.resolution = 0.04
    mb.render_resolution = 0.03
    mb.threshold = 0.4
    mb.elements[0].radius = 0.18
    mb.elements[0].co = (0.0, 0.03, 0.66)

    # Torso column — bulky winter jacket
    _add_ball(mb, 0.00, 0.02, 0.82, 0.17)
    _add_ball(mb, 0.00, -0.02, 1.00, 0.19)
    _add_ball(mb, 0.00, -0.03, 1.14, 0.17)
    _add_ball(mb, 0.00, -0.01, 1.26, 0.075)
    _add_ball(mb, 0.00, 0.02, 1.40, 0.125)

    # Wide shoulders that stay part of the jacket volume
    _add_ball(mb, -0.16, -0.04, 1.08, 0.12)
    _add_ball(mb, 0.16, -0.04, 1.08, 0.12)

    # Legs crouched down onto the board
    _add_ball(mb, -0.10, 0.06, 0.50, 0.09)
    _add_ball(mb, -0.11, 0.16, 0.32, 0.075)
    _add_ball(mb, -0.09, 0.14, 0.16, 0.065)
    _add_ball(mb, -0.09, 0.20, 0.07, 0.06)
    _add_ball(mb, 0.10, 0.00, 0.50, 0.09)
    _add_ball(mb, 0.11, 0.10, 0.32, 0.075)
    _add_ball(mb, 0.09, -0.06, 0.16, 0.065)
    _add_ball(mb, 0.09, 0.02, 0.07, 0.06)

    # Convert metaball to a real mesh
    bpy.ops.object.convert(target="MESH")
    obj = bpy.context.active_object
    obj.name = "RiderBody"
    rem = obj.modifiers.new("Remesh", "REMESH")
    rem.mode = "VOXEL"
    rem.voxel_size = 0.022
    rem.use_smooth_shade = True
    apply_mods(obj)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=0.012)
    bpy.ops.mesh.select_all(action="DESELECT")
    bpy.ops.mesh.select_loose()
    bpy.ops.mesh.delete(type="VERT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=66.0, island_margin=0.03)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.shade_smooth()
    obj.select_set(False)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.separate(type="LOOSE")
    bpy.ops.object.mode_set(mode="OBJECT")
    bodies = [o for o in bpy.data.objects if o.type == "MESH" and o.name.startswith("RiderBody")]
    bodies.sort(key=lambda o: len(o.data.vertices), reverse=True)
    keep = bodies[0]
    for o in bodies[1:]:
        bpy.data.objects.remove(o, do_unlink=True)
    obj = keep
    obj.name = "RiderBody"
    bpy.context.view_layer.objects.active = obj
    dims = tuple(round(v, 3) for v in obj.dimensions)
    print("BODY verts", len(obj.data.vertices), "dims", dims, "islands_removed", len(bodies) - 1)

    # Solid arms — boolean-union so they cannot float away
    arm_mat = obj.data.materials[0] if obj.data.materials else None
    for side, yaw in ((-1, 0.9), (1, -0.9)):
        bpy.ops.mesh.primitive_cylinder_add(
            vertices=16,
            radius=0.06,
            depth=0.34,
            location=(side * 0.22, 0.03, 0.94),
            rotation=(0.40, 0.0, side * 0.70),
        )
        arm = bpy.context.active_object
        arm.name = "ArmTmp"
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.058, location=(side * 0.34, 0.12, 0.78))
        hand = bpy.context.active_object
        hand.name = "HandTmp"
        for piece in (arm, hand):
            bpy.context.view_layer.objects.active = obj
            obj.select_set(True)
            boolm = obj.modifiers.new("Union", "BOOLEAN")
            boolm.operation = "UNION"
            boolm.solver = "FAST"
            boolm.object = piece
            apply_mods(obj)
            bpy.data.objects.remove(piece, do_unlink=True)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.shade_smooth()
    print("BODY+ARMS verts", len(obj.data.vertices), "dims", tuple(round(v, 3) for v in obj.dimensions))
    obj.select_set(False)
    return obj


def paint_body_materials(obj, mats):
    """Assign jacket / pants / skin / gloves / boots by vertex height & tags."""
    mesh = obj.data
    while len(mesh.materials) < 5:
        mesh.materials.append(None)
    mesh.materials[0] = mats["jacket"]
    mesh.materials[1] = mats["pants"]
    mesh.materials[2] = mats["skin"]
    mesh.materials[3] = mats["glove"]
    mesh.materials[4] = mats["boots"]

    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="OBJECT")
    for poly in mesh.polygons:
        vs = [mesh.vertices[i].co for i in poly.vertices]
        z = sum(v.z for v in vs) / len(vs)
        x = sum(abs(v.x) for v in vs) / len(vs)
        y = sum(v.y for v in vs) / len(vs)
        if z < 0.20:
            poly.material_index = 4  # boots
        elif z < 0.62:
            poly.material_index = 1  # pants
        elif z > 1.28 and abs(x) < 0.16:
            poly.material_index = 2  # face/neck
        elif z < 0.82 and x > 0.34:
            poly.material_index = 3
        elif z < 0.82 and x > 0.34:
            poly.material_index = 3
        elif z < 0.85 and abs(x) > 0.38:
            poly.material_index = 3  # gloves
        else:
            poly.material_index = 0  # jacket
    obj.select_set(False)


def build_helmet(mats):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=20, radius=0.13, location=(0.0, 0.01, 1.42))
    helm = bpy.context.active_object
    helm.name = "Helmet"
    helm.scale = (1.08, 1.10, 0.72)
    bpy.ops.object.transform_apply(scale=True)
    assign(helm, mats["helmet"])
    bpy.ops.object.shade_smooth()

    bpy.ops.mesh.primitive_cube_add(size=1, location=(0.0, 0.125, 1.38))
    visor = bpy.context.active_object
    visor.name = "Visor"
    visor.scale = (0.13, 0.035, 0.045)
    visor.rotation_euler = Euler((0.2, 0, 0), "XYZ")
    bpy.ops.object.transform_apply(scale=True, rotation=True)
    bev = visor.modifiers.new("Bevel", "BEVEL")
    bev.width = 0.012
    bev.segments = 3
    apply_mods(visor)
    assign(visor, mats["visor"])
    bpy.ops.object.shade_smooth()

    bpy.ops.mesh.primitive_cube_add(size=1, location=(0.0, 0.15, 1.385))
    lens = bpy.context.active_object
    lens.name = "Lens"
    lens.scale = (0.11, 0.012, 0.028)
    lens.rotation_euler = Euler((0.2, 0, 0), "XYZ")
    bpy.ops.object.transform_apply(scale=True, rotation=True)
    assign(lens, mats["lens"])
    bpy.ops.object.shade_smooth()
    return [helm, visor, lens]


def build_board(mats):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0.0, 0.04, 0.025))
    board = bpy.context.active_object
    board.name = "Snowboard"
    board.scale = (0.14, 0.78, 0.011)
    bpy.ops.object.transform_apply(scale=True)
    bev = board.modifiers.new("Bevel", "BEVEL")
    bev.width = 0.04
    bev.segments = 4
    sub = board.modifiers.new("Subsurf", "SUBSURF")
    sub.levels = 2
    apply_mods(board)
    # Pinch the tips by scaling end verts in X
    for v in board.data.vertices:
        t = abs(v.co.y) / 0.92
        if t > 0.72:
            fade = 1.0 - (t - 0.72) / 0.35 * 0.45
            v.co.x *= max(fade, 0.45)
            v.co.z += (t - 0.72) * 0.06
    assign(board, mats["board"])
    bpy.ops.object.shade_smooth()

    binds = []
    for name, loc in (("BindL", (-0.02, 0.12, 0.055)), ("BindR", (0.02, -0.08, 0.055))):
        bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
        b = bpy.context.active_object
        b.name = name
        b.scale = (0.09, 0.11, 0.02)
        bpy.ops.object.transform_apply(scale=True)
        assign(b, mats["bind"])
        binds.append(b)
    return [board] + binds


def build_ground():
    bpy.ops.mesh.primitive_plane_add(size=8, location=(0, 0, 0))
    g = bpy.context.active_object
    g.name = "PreviewSnow"
    mat = color_mat("Snow", (0.86, 0.92, 0.97, 1), roughness=0.85)
    assign(g, mat)
    return g


def setup_preview_camera(target_obj):
    cam_data = bpy.data.cameras.new("PreviewCam")
    cam_data.lens = 40
    cam = bpy.data.objects.new("PreviewCam", cam_data)
    bpy.context.scene.collection.objects.link(cam)
    # Chase cam: behind the rider (+Y), looking at the upper back
    loc = Vector((0.55, 2.20, 1.35))
    aim = Vector((0.0, 0.05, 0.80))
    cam.location = loc
    cam.rotation_euler = (aim - loc).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.camera = cam

    sun_data = bpy.data.lights.new("Sun", "SUN")
    sun_data.energy = 4.0
    sun_data.angle = 0.15
    sun = bpy.data.objects.new("Sun", sun_data)
    bpy.context.scene.collection.objects.link(sun)
    sun.rotation_euler = Euler((math.radians(50), math.radians(-20), math.radians(20)), "XYZ")

    fill_data = bpy.data.lights.new("Fill", "AREA")
    fill_data.energy = 80
    fill_data.size = 3
    fill = bpy.data.objects.new("Fill", fill_data)
    bpy.context.scene.collection.objects.link(fill)
    fill.location = (1.6, -1.2, 2.2)
    fill.rotation_euler = Euler((math.radians(60), 0, math.radians(40)), "XYZ")

    world = bpy.context.scene.world
    if world is None:
        world = bpy.data.worlds.new("World")
        bpy.context.scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.55, 0.72, 0.88, 1)
        bg.inputs[1].default_value = 0.8
    return cam


def render_preview():
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 720
    scene.render.resolution_y = 1280
    scene.render.resolution_percentage = 100
    scene.render.filepath = OUT_PREVIEW
    scene.render.image_settings.file_format = "PNG"
    scene.render.film_transparent = False
    os.makedirs(os.path.dirname(OUT_PREVIEW), exist_ok=True)
    bpy.ops.render.render(write_still=True)
    print("PREVIEW", OUT_PREVIEW)


def export_glb(export_objects):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in export_objects:
        obj.select_set(True)
        obj.hide_render = False
        obj.hide_viewport = False
    bpy.context.view_layer.objects.active = export_objects[0]
    os.makedirs(os.path.dirname(OUT_GLB), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=OUT_GLB,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_materials="EXPORT",
        export_cameras=False,
        export_lights=False,
    )
    print("WROTE", OUT_GLB)


def main():
    reset()
    mats = {
        "jacket": tex_mat("Jacket", "jacket.jpg", roughness=0.58),
        "pants": tex_mat("Pants", "pants.jpg", roughness=0.6),
        "helmet": tex_mat("Helmet", "helmet.jpg", roughness=0.18, metallic=0.18, clearcoat=0.4),
        "board": tex_mat("Board", "board.jpg", roughness=0.22, clearcoat=0.7),
        "skin": tex_mat("Skin", "skin.jpg", roughness=0.4),
        "boots": tex_mat("Boots", "boots.jpg", roughness=0.5),
        "glove": color_mat("Glove", (0.07, 0.07, 0.08, 1), roughness=0.55),
        "visor": color_mat("Visor", (0.03, 0.03, 0.04, 1), roughness=0.12, metallic=0.35),
        "lens": color_mat("Lens", (0.04, 0.08, 0.12, 1), roughness=0.05, metallic=0.65),
        "bind": color_mat("Bind", (0.08, 0.08, 0.09, 1), roughness=0.4, metallic=0.15),
    }

    body = build_skin_body()
    paint_body_materials(body, mats)
    helm_parts = build_helmet(mats)
    board_parts = build_board(mats)

    root = bpy.data.objects.new("Rider", None)
    bpy.context.scene.collection.objects.link(root)
    # slight lean into the slope
    root.rotation_euler = Euler((0.0, 0.0, 0.0), "XYZ")
    for obj in [body] + helm_parts + board_parts:
        obj.parent = root

    ground = build_ground()
    setup_preview_camera(body)
    render_preview()

    ground.hide_render = True
    export_glb([root, body] + helm_parts + board_parts)


if __name__ == "__main__":
    main()
