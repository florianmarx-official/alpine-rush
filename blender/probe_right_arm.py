"""Render stand pose with several right-arm euler guesses."""
import math
import os
import bpy
from mathutils import Euler, Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FBX = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Model", "characterMedium.fbx")
SKIN = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Skins", "skaterMaleA.png")
PREV = os.path.join(ROOT, "export")

BASE = {
    "LeftArm": (8, 0, -74),
    "LeftForeArm": (18, 0, -12),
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

VARIANTS = [
    ("v0_current", (-74, 0, -8), (12, 0, 18)),
    ("v1_more_drop", (-84, 0, 0), (10, 0, 8)),
    ("v2_tuck_y", (-80, 12, 0), (8, 0, 10)),
    ("v3_z_tuck", (-78, 0, 14), (6, 0, 6)),
    ("v4_mirrorish", (-82, 8, 6), (14, 0, -8)),
    ("v5_in_and_down", (-88, 10, 8), (16, 0, 4)),
]


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)


def add_euler(arm, name, xyz):
    pb = arm.pose.bones[name]
    pb.rotation_mode = "XYZ"
    e = pb.rotation_euler.copy()
    e.x += math.radians(xyz[0])
    e.y += math.radians(xyz[1])
    e.z += math.radians(xyz[2])
    pb.rotation_euler = e


def setup_cam(kind):
    cam = bpy.data.objects.get("C")
    if cam is None:
        data = bpy.data.cameras.new("C")
        data.lens = 38
        cam = bpy.data.objects.new("C", data)
        bpy.context.scene.collection.objects.link(cam)
        bpy.context.scene.camera = cam
    if kind == "front":
        loc, aim = Vector((0.15, -3.15, 1.65)), Vector((0, 0, 0.85))
    else:
        loc, aim = Vector((-2.15, 2.85, 1.85)), Vector((0, 0.04, 0.85))
    cam.location = loc
    cam.rotation_euler = (aim - loc).to_track_quat("-Z", "Y").to_euler()


def render(path):
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 420
    sc.render.resolution_y = 720
    sc.render.filepath = path
    sc.render.image_settings.file_format = "PNG"
    bpy.ops.render.render(write_still=True)
    print("WROTE", path)


for name, rarm, rfore in VARIANTS:
    reset()
    bpy.ops.import_scene.fbx(filepath=FBX, automatic_bone_orientation=True)
    mesh = [o for o in bpy.data.objects if o.type == "MESH"][0]
    arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
    if os.path.isfile(SKIN):
        mat = bpy.data.materials.new("S")
        mat.use_nodes = True
        img = bpy.data.images.load(SKIN)
        tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
        tex.image = img
        mat.node_tree.links.new(tex.outputs["Color"], mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
        mesh.data.materials.clear()
        mesh.data.materials.append(mat)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    for bn, xyz in BASE.items():
        add_euler(arm, bn, xyz)
    add_euler(arm, "RightArm", rarm)
    add_euler(arm, "RightForeArm", rfore)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.mesh.primitive_plane_add(size=12)
    sun = bpy.data.lights.new("S", "SUN")
    sun.energy = 5
    so = bpy.data.objects.new("S", sun)
    bpy.context.scene.collection.objects.link(so)
    so.rotation_euler = Euler((math.radians(50), math.radians(-28), 0), "XYZ")
    setup_cam("front")
    render(os.path.join(PREV, "arm_%s_front.png" % name))
    setup_cam("34r")
    render(os.path.join(PREV, "arm_%s_34r.png" % name))
    rh = arm.matrix_world @ arm.pose.bones["RightHand"].head
    lh = arm.matrix_world @ arm.pose.bones["LeftHand"].head
    print(name, "Lhand", tuple(round(v, 3) for v in lh), "Rhand", tuple(round(v, 3) for v in rh), "span", round(abs(lh.x - rh.x), 3))

print("DONE")
