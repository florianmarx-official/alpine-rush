"""Compare slide leg Euler signs so knees bend forward, not backward."""
import math
import os
import bpy
from mathutils import Euler, Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FBX = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Model", "characterMedium.fbx")
SKIN = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Skins", "skaterMaleA.png")
PREV = os.path.join(ROOT, "export")

BODY = {
    "LeftArm": (18, 0, -68),
    "RightArm": (-78, 0, 0),
    "LeftForeArm": (32, 0, -8),
    "RightForeArm": (12, 0, 10),
    "LeftFoot": (22, 0, 0),
    "RightFoot": (22, 0, 0),
    "Hips": (10, 0, 0),
    "Spine": (28, 0, 0),
    "Chest": (16, 0, 0),
    "Neck": (-14, 0, 0),
    "Head": (-4, 0, 0),
}

# name, upleg_x, shin_x, hips_x
VARIANTS = [
    ("k0_current", 64, -88, 10),
    ("k1_flip_thigh", -64, -88, 10),
    ("k2_flip_shin", 64, 88, 10),
    ("k3_flip_both", -64, 88, 10),
    ("k4_fwd_soft", -48, 62, 6),
    ("k5_fwd_deep", -58, 78, 8),
]


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)


def add_euler(arm, name, xyz):
    pb = arm.pose.bones.get(name)
    if pb is None:
        return
    pb.rotation_mode = "XYZ"
    e = pb.rotation_euler.copy()
    e.x += math.radians(xyz[0])
    e.y += math.radians(xyz[1])
    e.z += math.radians(xyz[2])
    pb.rotation_euler = e


def pose(arm, up_x, shin_x, hips_x):
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    for name, xyz in BODY.items():
        add_euler(arm, name, xyz)
    add_euler(arm, "Hips", (hips_x - BODY["Hips"][0], 0, 0))
    add_euler(arm, "LeftUpLeg", (up_x, 7, 10))
    add_euler(arm, "RightUpLeg", (up_x, -7, -10))
    add_euler(arm, "LeftLeg", (shin_x, 0, 0))
    add_euler(arm, "RightLeg", (shin_x, 0, 0))
    bpy.context.view_layer.update()
    bpy.ops.object.mode_set(mode="OBJECT")


def setup_world():
    sun_data = bpy.data.lights.new("Sun", "SUN")
    sun_data.energy = 5.2
    sun = bpy.data.objects.new("Sun", sun_data)
    bpy.context.scene.collection.objects.link(sun)
    sun.rotation_euler = Euler((math.radians(50), math.radians(-28), 0), "XYZ")
    bpy.ops.mesh.primitive_plane_add(size=16, location=(0, 0, 0))
    g = bpy.context.active_object
    mat = bpy.data.materials.new("Snow")
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.9, 0.94, 0.97, 1)
    g.data.materials.append(mat)


def cam(kind):
    c = bpy.data.objects.get("C")
    if c is None:
        data = bpy.data.cameras.new("C")
        c = bpy.data.objects.new("C", data)
        bpy.context.scene.collection.objects.link(c)
        bpy.context.scene.camera = c
    if kind == "back":
        loc, aim, lens = Vector((0.08, 3.55, 2.15)), Vector((0.0, 0.06, 0.85)), 35
    else:
        loc, aim, lens = Vector((-2.15, 2.85, 1.85)), Vector((0.0, 0.04, 0.85)), 38
    c.data.lens = lens
    c.location = loc
    c.rotation_euler = (aim - loc).to_track_quat("-Z", "Y").to_euler()


def render(path):
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 420
    sc.render.resolution_y = 720
    sc.render.filepath = path
    sc.render.image_settings.file_format = "PNG"
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.render.render(write_still=True)
    print("WROTE", path)


for name, up_x, shin_x, hips_x in VARIANTS:
    reset()
    bpy.ops.import_scene.fbx(filepath=FBX, automatic_bone_orientation=True)
    mesh = [o for o in bpy.data.objects if o.type == "MESH"][0]
    arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
    mat = bpy.data.materials.new("Skin")
    mat.use_nodes = True
    img = bpy.data.images.load(SKIN)
    tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = img
    mat.node_tree.links.new(tex.outputs["Color"], mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
    mesh.data.materials.clear()
    mesh.data.materials.append(mat)
    pose(arm, up_x, shin_x, hips_x)
    setup_world()
    for kind in ("back", "34r"):
        cam(kind)
        render(os.path.join(PREV, "slide_%s_%s.png" % (name, kind)))
print("DONE probes")
