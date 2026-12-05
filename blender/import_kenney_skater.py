"""Pose Kenney skater with local Euler offsets. Never set bone matrices."""

import math
import os
import shutil

import bpy
from mathutils import Euler, Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FBX = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Model", "characterMedium.fbx")
SKIN = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Skins", "skaterMaleA.png")
BOARD_TEX = os.path.join(ROOT, "godot", "assets", "textures", "board.jpg")
OUT_DIR = os.path.join(ROOT, "godot", "assets", "models")
PREV = os.path.join(ROOT, "export")


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)


def tex_mat(name, path, roughness=0.5, metallic=0.0, clearcoat=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    if os.path.isfile(path):
        img = bpy.data.images.load(path)
        tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
        tex.image = img
        tex.interpolation = "Cubic"
        mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = roughness
    if "Metallic" in bsdf.inputs:
        bsdf.inputs["Metallic"].default_value = metallic
    if "Clearcoat" in bsdf.inputs:
        bsdf.inputs["Clearcoat"].default_value = clearcoat
    return mat


def color_mat(name, rgba, roughness=0.4, metallic=0.0, clearcoat=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = rgba
    bsdf.inputs["Roughness"].default_value = roughness
    if "Metallic" in bsdf.inputs:
        bsdf.inputs["Metallic"].default_value = metallic
    if "Clearcoat" in bsdf.inputs:
        bsdf.inputs["Clearcoat"].default_value = clearcoat
    return mat


def add_euler(arm, name, xyz_deg):
    pb = arm.pose.bones.get(name)
    if pb is None:
        print("missing", name)
        return
    pb.rotation_mode = "XYZ"
    e = pb.rotation_euler.copy()
    e.x += math.radians(xyz_deg[0])
    e.y += math.radians(xyz_deg[1])
    e.z += math.radians(xyz_deg[2])
    pb.rotation_euler = e


def apply_offsets(arm, offsets):
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    for name, xyz in offsets.items():
        add_euler(arm, name, xyz)
    bpy.context.view_layer.update()
    bpy.ops.object.mode_set(mode="OBJECT")


# Local-axis offsets measured against this rig's rest T-pose.
# LeftArm drops around local Z. RightArm drops around local X.
STAND = {
    "LeftArm": (8, 0, -74),
    "RightArm": (-84, 0, 0),
    "LeftForeArm": (18, 0, -12),
    "RightForeArm": (10, 0, 8),
    "LeftUpLeg": (22, 5, 7),
    "RightUpLeg": (22, -5, -7),
    "LeftLeg": (-28, 0, 0),
    "RightLeg": (-28, 0, 0),
    "LeftFoot": (8, 0, 0),
    "RightFoot": (8, 0, 0),
    "Spine": (12, 0, 0),
    "Chest": (6, 0, 0),
    "Neck": (-7, 0, 0),
}

JUMP = {
    "LeftArm": (4, 0, -30),
    "RightArm": (-34, 0, 0),
    "LeftForeArm": (8, 0, -6),
    "RightForeArm": (8, 0, 8),
    "LeftUpLeg": (4, 3, 4),
    "RightUpLeg": (4, -3, -4),
    "LeftLeg": (-6, 0, 0),
    "RightLeg": (-6, 0, 0),
    "Spine": (2, 0, 0),
    "Chest": (-6, 0, 0),
    "Neck": (6, 0, 0),
}

SLIDE = {
    "LeftArm": (18, 0, -68),
    "RightArm": (-78, 0, 0),
    "LeftForeArm": (32, 0, -8),
    "RightForeArm": (12, 0, 10),
    "LeftUpLeg": (-52, 7, 10),
    "RightUpLeg": (-52, -7, -10),
    "LeftLeg": (98, 0, 0),
    "RightLeg": (98, 0, 0),
    "LeftFoot": (16, 0, 0),
    "RightFoot": (16, 0, 0),
    "Hips": (14, 0, 0),
    "Spine": (28, 0, 0),
    "Chest": (16, 0, 0),
    "Neck": (-14, 0, 0),
    "Head": (-4, 0, 0),
}


def world_of(arm, name, tail=False):
    pb = arm.pose.bones.get(name)
    if pb is None:
        return Vector((0, 0, 0))
    return arm.matrix_world @ (pb.tail if tail else pb.head)


def print_pose(arm, label):
    bpy.context.view_layer.update()
    lh = world_of(arm, "LeftHand")
    rh = world_of(arm, "RightHand")
    hips = world_of(arm, "Hips")
    head = world_of(arm, "Head")
    print(
        "POSE", label,
        "span", round(abs(lh.x - rh.x), 3),
        "Lhand", tuple(round(v, 3) for v in lh),
        "Rhand", tuple(round(v, 3) for v in rh),
        "hips_z", round(hips.z, 3),
        "head_z", round(head.z, 3),
    )


def apply_armature(mesh):
    bpy.context.view_layer.objects.active = mesh
    mesh.select_set(True)
    for mod in list(mesh.modifiers):
        if mod.type == "ARMATURE":
            bpy.ops.object.modifier_apply(modifier=mod.name)
    mesh.select_set(False)


def primitive(typ, name, loc, scale, mat, rot=None):
    if typ == "cube":
        bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    elif typ == "cyl":
        bpy.ops.mesh.primitive_cylinder_add(radius=0.5, depth=1, location=loc, vertices=24)
    else:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.5, location=loc, segments=16, ring_count=8)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = scale
    if rot is not None:
        obj.rotation_euler = rot
    bpy.ops.object.transform_apply(scale=True, rotation=True)
    obj.data.materials.append(mat)
    return obj


def shape_deck(deck, half_len=0.78, waist=0.128, tip=0.148):
    max_x = max((abs(v.co.x) for v in deck.data.vertices), default=0.15) or 0.15
    lift = half_len * 0.07
    camber = half_len * 0.008
    for v in deck.data.vertices:
        t = v.co.y / max(half_len, 1e-6)
        at = min(1.0, abs(t))
        half_w = waist + (tip - waist) * (t * t)
        if at > 0.78:
            fade = (1.0 - at) / 0.22
            half_w *= max(0.18, math.sin(max(fade, 0.0) * math.pi * 0.5) * 0.35 + 0.65 * max(fade, 0.0))
            v.co.z += (at - 0.78) / 0.22 * lift
        v.co.z += (1.0 - at * at) * camber
        if abs(v.co.x) > 1e-6:
            sign = 1.0 if v.co.x > 0 else -1.0
            v.co.x = sign * half_w * (abs(v.co.x) / max_x)


def project_uv_top(obj):
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.cube_project(cube_size=1.7, correct_aspect=True, scale_to_bounds=True)
    bpy.ops.object.mode_set(mode="OBJECT")
    obj.select_set(False)


def make_snowboard(arm, unit):
    """unit = 1/root.scale so the board stays ~1.55m after the character is scaled."""
    bpy.context.view_layer.update()
    lf = world_of(arm, "LeftFoot")
    rf = world_of(arm, "RightFoot")
    mid = (lf + rf) * 0.5
    u = unit

    topsheet = tex_mat("TopSheet", BOARD_TEX, 0.16, 0.12, 0.9)
    base = color_mat("PTex", (0.03, 0.03, 0.035, 1), 0.42, 0.05)
    steel = color_mat("EdgeSteel", (0.74, 0.76, 0.80, 1), 0.16, 0.96)
    bind = color_mat("BindBlack", (0.06, 0.06, 0.07, 1), 0.38, 0.14)
    high = color_mat("Highback", (0.09, 0.09, 0.11, 1), 0.34, 0.08)
    strap = color_mat("Strap", (0.05, 0.20, 0.58, 1), 0.42)
    buckle = color_mat("Buckle", (0.78, 0.64, 0.16, 1), 0.22, 0.88)

    # Final size after root scale: ~34cm wide, 1.38m long.
    bpy.ops.mesh.primitive_cube_add(size=1, location=(mid.x, mid.y + 0.04 * u, 0.016 * u))
    deck = bpy.context.active_object
    deck.name = "Snowboard"
    deck.scale = (0.36 * u, 1.38 * u, 0.018 * u)
    bpy.ops.object.transform_apply(scale=True)
    sub = deck.modifiers.new("Sub", "SUBSURF")
    sub.levels = 3
    sub.render_levels = 3
    bpy.context.view_layer.objects.active = deck
    bpy.ops.object.modifier_apply(modifier="Sub")
    shape_deck(deck, half_len=0.69 * u, waist=0.165 * u, tip=0.185 * u)
    bev = deck.modifiers.new("Bevel", "BEVEL")
    bev.width = 0.010 * u
    bev.segments = 2
    bpy.ops.object.modifier_apply(modifier="Bevel")
    bpy.ops.object.shade_smooth()
    project_uv_top(deck)
    deck.data.materials.append(topsheet)

    bpy.ops.mesh.primitive_cube_add(size=1, location=(mid.x, mid.y + 0.04 * u, 0.004 * u))
    ptex = bpy.context.active_object
    ptex.name = "BoardBase"
    ptex.scale = (0.348 * u, 1.34 * u, 0.005 * u)
    bpy.ops.object.transform_apply(scale=True)
    shape_deck(ptex, half_len=0.67 * u, waist=0.158 * u, tip=0.176 * u)
    ptex.data.materials.append(base)

    bpy.ops.mesh.primitive_cube_add(size=1, location=(mid.x, mid.y + 0.04 * u, 0.007 * u))
    edge = bpy.context.active_object
    edge.name = "BoardEdges"
    edge.scale = (0.372 * u, 1.36 * u, 0.003 * u)
    bpy.ops.object.transform_apply(scale=True)
    shape_deck(edge, half_len=0.68 * u, waist=0.170 * u, tip=0.190 * u)
    edge.data.materials.append(steel)

    parts = [deck, ptex, edge]
    for side, foot in (("L", lf), ("R", rf)):
        fx, fy = foot.x, foot.y
        plate = primitive("cube", "Bind%s" % side, (fx, fy, 0.032 * u), (0.125 * u, 0.165 * u, 0.016 * u), bind)
        hb = primitive(
            "cube",
            "Highback%s" % side,
            (fx, fy + 0.078 * u, 0.118 * u),
            (0.118 * u, 0.022 * u, 0.150 * u),
            high,
            rot=Euler((math.radians(22), 0, 0), "XYZ"),
        )
        ankle = primitive("cube", "Ankle%s" % side, (fx, fy + 0.014 * u, 0.092 * u), (0.138 * u, 0.032 * u, 0.018 * u), strap)
        toe = primitive("cube", "Toe%s" % side, (fx, fy - 0.050 * u, 0.056 * u), (0.130 * u, 0.024 * u, 0.014 * u), strap)
        gold = primitive("cube", "Buckle%s" % side, (fx + 0.058 * u, fy + 0.014 * u, 0.096 * u), (0.020 * u, 0.024 * u, 0.014 * u), buckle)
        parts.extend([plate, hb, ankle, toe, gold])
    return parts


def setup_world():
    bpy.ops.mesh.primitive_plane_add(size=16, location=(0, 0, 0))
    g = bpy.context.active_object
    g.name = "PreviewSnow"
    g.data.materials.append(color_mat("Snow", (0.90, 0.94, 0.97, 1), 0.92))

    sun_data = bpy.data.lights.new("Sun", "SUN")
    sun_data.energy = 5.2
    sun = bpy.data.objects.new("Sun", sun_data)
    bpy.context.scene.collection.objects.link(sun)
    sun.rotation_euler = Euler((math.radians(50), math.radians(-28), 0), "XYZ")

    fill_data = bpy.data.lights.new("Fill", "AREA")
    fill_data.energy = 180
    fill_data.size = 4
    fill = bpy.data.objects.new("Fill", fill_data)
    bpy.context.scene.collection.objects.link(fill)
    fill.location = (-1.6, -1.2, 2.2)

    world = bpy.data.worlds.new("World")
    bpy.context.scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.58, 0.74, 0.90, 1)
    bg.inputs[1].default_value = 0.95
    return g


CAMERAS = {
    "34": (Vector((2.15, 2.85, 1.85)), Vector((0.0, 0.04, 0.85)), 38),
    "34r": (Vector((-2.15, 2.85, 1.85)), Vector((0.0, 0.04, 0.85)), 38),
    "back": (Vector((0.08, 3.55, 2.15)), Vector((0.0, 0.06, 0.85)), 35),
    "front": (Vector((0.15, -3.15, 1.65)), Vector((0.0, 0.0, 0.85)), 38),
}


def set_camera(kind):
    cam = bpy.data.objects.get("PreviewCam")
    if cam is None:
        cam_data = bpy.data.cameras.new("PreviewCam")
        cam = bpy.data.objects.new("PreviewCam", cam_data)
        bpy.context.scene.collection.objects.link(cam)
        bpy.context.scene.camera = cam
    loc, aim, lens = CAMERAS[kind]
    cam.data.lens = lens
    cam.location = loc
    cam.rotation_euler = (aim - loc).to_track_quat("-Z", "Y").to_euler()


def render(path, res=(640, 1100)):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = res[0]
    scene.render.resolution_y = res[1]
    scene.render.filepath = path
    scene.render.image_settings.file_format = "PNG"
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.render.render(write_still=True)
    print("PREVIEW", path)


def export_glb(path):
    bpy.ops.object.select_all(action="DESELECT")
    skip = {"PreviewSnow", "PreviewCam", "Sun", "Fill"}
    for obj in bpy.data.objects:
        if obj.name in skip:
            continue
        if obj.type in {"MESH", "ARMATURE", "EMPTY"}:
            obj.select_set(True)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_materials="EXPORT",
        export_cameras=False,
        export_lights=False,
    )
    print("WROTE", path)


def mesh_bounds():
    min_c = Vector((1e9, 1e9, 1e9))
    max_c = Vector((-1e9, -1e9, -1e9))
    for m in [o for o in bpy.data.objects if o.type == "MESH" and o.name != "PreviewSnow"]:
        for v in m.bound_box:
            w = m.matrix_world @ Vector(v)
            min_c.x, max_c.x = min(min_c.x, w.x), max(max_c.x, w.x)
            min_c.y, max_c.y = min(min_c.y, w.y), max(max_c.y, w.y)
            min_c.z, max_c.z = min(min_c.z, w.z), max(max_c.z, w.z)
    return min_c, max_c


def load_character():
    reset()
    bpy.ops.import_scene.fbx(filepath=FBX, automatic_bone_orientation=True)
    mesh = [o for o in bpy.data.objects if o.type == "MESH"][0]
    arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
    skin = tex_mat("SkaterSkin", SKIN, 0.62)
    mesh.data.materials.clear()
    mesh.data.materials.append(skin)
    return mesh, arm


def wrap_and_board(arm):
    min_c, max_c = mesh_bounds()
    height = max(max_c.z - min_c.z, 0.001)
    width = max_c.x - min_c.x
    print("bounds h", round(height, 3), "w", round(width, 3), "minz", round(min_c.z, 3))
    root = bpy.data.objects.new("Rider", None)
    bpy.context.scene.collection.objects.link(root)
    # Same world scale for every pose so a duck stays shorter than stand.
    scale = 1.55 / 3.77
    root.scale = (scale, scale, scale)
    root.location = (0.0, 0.0, -min_c.z * scale)
    for obj in list(bpy.data.objects):
        if obj != root and obj.parent is None and obj.type in {"MESH", "ARMATURE", "EMPTY"}:
            obj.parent = root
    for part in make_snowboard(arm, 1.0 / scale):
        part.parent = root
    return height, width


def render_views(prefix):
    setup_world()
    for kind in ("34", "34r", "back", "front"):
        set_camera(kind)
        suffix = "" if kind == "34" else "_" + kind
        render(os.path.join(PREV, prefix + suffix + ".png"))


def build(offsets, glb_name, preview_name):
    mesh, arm = load_character()
    apply_offsets(arm, offsets)
    print_pose(arm, preview_name)
    apply_armature(mesh)
    wrap_and_board(arm)
    render_views(preview_name.replace(".png", ""))
    if "PreviewSnow" in bpy.data.objects:
        bpy.data.objects.remove(bpy.data.objects["PreviewSnow"], do_unlink=True)
    export_glb(os.path.join(OUT_DIR, glb_name))


if __name__ == "__main__":
    only = [a for a in os.sys.argv if a in {"stand", "jump", "slide", "all"}]
    which = only[-1] if only else "all"
    if which in {"stand", "all"}:
        build(STAND, "rider_stand.glb", "pose_stand.png")
    if which in {"jump", "all"}:
        build(JUMP, "rider_jump.glb", "pose_jump.png")
    if which in {"slide", "all"}:
        build(SLIDE, "rider_slide.glb", "pose_slide.png")
    if which in {"stand", "all"} and os.path.isfile(os.path.join(OUT_DIR, "rider_stand.glb")):
        shutil.copyfile(os.path.join(OUT_DIR, "rider_stand.glb"), os.path.join(OUT_DIR, "rider.glb"))
    print("DONE", which)
