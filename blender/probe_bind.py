"""Find a posing method that actually drops the Kenney arms."""
import math
import os
import bpy
from mathutils import Euler, Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FBX = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Model", "characterMedium.fbx")
SKIN = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Skins", "skaterMaleA.png")
IDLE = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Animations", "idle.fbx")
JUMP = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Animations", "jump.fbx")
PREV = os.path.join(ROOT, "export")


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)


def setup_cam():
    bpy.ops.mesh.primitive_plane_add(size=14, location=(0, 0, 0))
    cam_data = bpy.data.cameras.new("C")
    cam_data.lens = 38
    cam = bpy.data.objects.new("C", cam_data)
    bpy.context.scene.collection.objects.link(cam)
    loc = Vector((3.4, 4.6, 2.6))
    aim = Vector((0.0, 0.05, 1.5))
    cam.location = loc
    cam.rotation_euler = (aim - loc).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.camera = cam
    sun_data = bpy.data.lights.new("S", "SUN")
    sun_data.energy = 5
    sun = bpy.data.objects.new("S", sun_data)
    bpy.context.scene.collection.objects.link(sun)
    sun.rotation_euler = Euler((math.radians(50), math.radians(-28), 0), "XYZ")
    world = bpy.data.worlds.new("W")
    bpy.context.scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.58, 0.74, 0.90, 1)


def render(name):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 480
    scene.render.resolution_y = 800
    scene.render.filepath = os.path.join(PREV, name)
    scene.render.image_settings.file_format = "PNG"
    bpy.ops.render.render(write_still=True)
    print("WROTE", name)


def span(arm):
    bpy.context.view_layer.update()
    lh = arm.matrix_world @ arm.pose.bones["LeftHand"].head
    rh = arm.matrix_world @ arm.pose.bones["RightHand"].head
    print("  span", round(abs(lh.x - rh.x), 3), "L", tuple(round(v, 3) for v in lh), "R", tuple(round(v, 3) for v in rh))


def dump_action_curves():
    print("=== ACTION CURVES LeftArm ===")
    for act in bpy.data.actions:
        print("ACTION", act.name)
        for fc in act.fcurves:
            if "LeftArm" in fc.data_path and "quat" in fc.data_path:
                kps = [(round(k.co[0], 1), round(k.co[1], 4)) for k in fc.keyframe_points[:4]]
                print(" ", fc.data_path, fc.array_index, kps)


# --- Test A: keep animation armature, bind mesh to it ---
reset()
bpy.ops.import_scene.fbx(filepath=FBX, automatic_bone_orientation=True)
mesh = [o for o in bpy.data.objects if o.type == "MESH"][0]
arm_char = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
# skin
if os.path.isfile(SKIN):
    mat = bpy.data.materials.new("S")
    mat.use_nodes = True
    img = bpy.data.images.load(SKIN)
    tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = img
    mat.node_tree.links.new(tex.outputs["Color"], mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
    mesh.data.materials.clear()
    mesh.data.materials.append(mat)

before = set(bpy.data.objects.keys())
bpy.ops.import_scene.fbx(filepath=IDLE, automatic_bone_orientation=True)
new_arms = [o for o in bpy.data.objects if o.type == "ARMATURE" and o.name not in before]
print("new arms from idle", [a.name for a in new_arms])
arm_idle = new_arms[0] if new_arms else None
dump_action_curves()

if arm_idle:
    print("idle arm action", arm_idle.animation_data.action.name if arm_idle.animation_data and arm_idle.animation_data.action else None)
    # pick Idle action
    idle_act = None
    for a in bpy.data.actions:
        if "idle" in a.name.lower() and "targeting" not in a.name.lower():
            idle_act = a
            break
    print("idle_act", idle_act.name if idle_act else None)
    if arm_idle.animation_data is None:
        arm_idle.animation_data_create()
    arm_idle.animation_data.action = idle_act
    for pb in arm_idle.pose.bones:
        pb.rotation_mode = "QUATERNION"
    bpy.context.scene.frame_set(16)
    bpy.context.view_layer.update()
    print("idle armature LeftArm quat", tuple(round(v, 4) for v in arm_idle.pose.bones["LeftArm"].rotation_quaternion))
    span(arm_idle)

    # bind mesh to idle armature
    for mod in mesh.modifiers:
        if mod.type == "ARMATURE":
            mod.object = arm_idle
    arm_char.hide_render = True
    arm_char.hide_viewport = True
    setup_cam()
    span(arm_idle)
    render("probe_bind_idle.png")

# --- Test B: local euler drops on character armature ---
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

def add_euler(name, axis, deg):
    pb = arm.pose.bones[name]
    pb.rotation_mode = "XYZ"
    e = pb.rotation_euler.copy()
    e[axis] += math.radians(deg)
    pb.rotation_euler = e

# Drop both arms: try a grid of local-axis rotations in separate renders? Do a known combo.
# LeftArm local Z -80, RightArm local X -80 from rest-axis analysis.
add_euler("LeftArm", 2, -80)
add_euler("RightArm", 0, -80)
add_euler("LeftForeArm", 0, -20)
add_euler("RightForeArm", 2, 20)
add_euler("LeftUpLeg", 0, 18)
add_euler("RightUpLeg", 0, 18)
add_euler("LeftLeg", 0, -22)
add_euler("RightLeg", 0, -22)
add_euler("Spine", 0, 8)
bpy.ops.object.mode_set(mode="OBJECT")
setup_cam()
span(arm)
print("LeftArm euler", tuple(round(math.degrees(v), 1) for v in arm.pose.bones["LeftArm"].rotation_euler))
print("RightArm euler", tuple(round(math.degrees(v), 1) for v in arm.pose.bones["RightArm"].rotation_euler))
render("probe_euler_v1.png")
print("DONE")
