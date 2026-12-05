"""Dump Kenney armature axes and animation actions."""
import os
import bpy
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FBX = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Model", "characterMedium.fbx")
ANIMS = os.path.join(ROOT, "assets", "third_party", "kenney_pro", "Animations")
OUT = os.path.join(ROOT, "export", "bone_dump.txt")


def dump_arm(label, arm, fh):
    fh.write("\n===== %s armature=%s =====\n" % (label, arm.name))
    fh.write("arm world loc %s rot %s scale %s\n" % (
        tuple(round(x, 4) for x in arm.location),
        tuple(round(x, 4) for x in arm.rotation_euler),
        tuple(round(x, 4) for x in arm.scale),
    ))
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    names = sorted(b.name for b in arm.pose.bones)
    fh.write("bones %d: %s\n" % (len(names), ", ".join(names)))
    for name in names:
        pb = arm.pose.bones[name]
        head = arm.matrix_world @ pb.head
        tail = arm.matrix_world @ pb.tail
        y = (tail - head)
        fh.write(
            "  %-16s parent=%-16s head=(%6.3f %6.3f %6.3f) tail=(%6.3f %6.3f %6.3f) "
            "len=%.3f y=(%6.3f %6.3f %6.3f) x_axis=(%5.2f %5.2f %5.2f) "
            "z_axis=(%5.2f %5.2f %5.2f) loc=%s quat=%s euler=%s\n"
            % (
                name,
                pb.parent.name if pb.parent else "-",
                head.x, head.y, head.z,
                tail.x, tail.y, tail.z,
                y.length,
                y.x, y.y, y.z,
                pb.x_axis.x, pb.x_axis.y, pb.x_axis.z,
                pb.z_axis.x, pb.z_axis.y, pb.z_axis.z,
                tuple(round(v, 3) for v in pb.location),
                tuple(round(v, 3) for v in pb.rotation_quaternion),
                tuple(round(v, 3) for v in pb.rotation_euler),
            )
        )
    bpy.ops.object.mode_set(mode="OBJECT")


def dump_actions(fh):
    fh.write("\n===== ACTIONS =====\n")
    for act in bpy.data.actions:
        fcurves = list(act.fcurves)
        frames = []
        for fc in fcurves:
            for kp in fc.keyframe_points:
                frames.append(kp.co[0])
        if frames:
            fh.write("  %s frames %.1f-%.1f curves=%d\n" % (
                act.name, min(frames), max(frames), len(fcurves)))
        else:
            fh.write("  %s (empty)\n" % act.name)
        # sample a few bone paths
        paths = sorted(set(fc.data_path for fc in fcurves))[:12]
        for p in paths:
            fh.write("    %s\n" % p)


bpy.ops.wm.read_factory_settings(use_empty=True)
for obj in list(bpy.data.objects):
    bpy.data.objects.remove(obj, do_unlink=True)

os.makedirs(os.path.dirname(OUT), exist_ok=True)
with open(OUT, "w", encoding="utf-8") as fh:
    fh.write("IMPORT MODEL automatic_bone_orientation=True\n")
    bpy.ops.import_scene.fbx(filepath=FBX, automatic_bone_orientation=True)
    arms = [o for o in bpy.data.objects if o.type == "ARMATURE"]
    meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    fh.write("meshes: %s\n" % [m.name for m in meshes])
    for a in arms:
        dump_arm("MODEL+auto", a, fh)
    dump_actions(fh)

    # wipe and import without auto orient
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    fh.write("\n\nIMPORT MODEL automatic_bone_orientation=False\n")
    bpy.ops.import_scene.fbx(filepath=FBX, automatic_bone_orientation=False)
    arms = [o for o in bpy.data.objects if o.type == "ARMATURE"]
    for a in arms:
        dump_arm("MODEL+raw", a, fh)

    for anim in ("idle.fbx", "jump.fbx", "run.fbx"):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        for obj in list(bpy.data.objects):
            bpy.data.objects.remove(obj, do_unlink=True)
        path = os.path.join(ANIMS, anim)
        fh.write("\n\nIMPORT ANIM %s auto=True\n" % anim)
        bpy.ops.import_scene.fbx(filepath=path, automatic_bone_orientation=True)
        arms = [o for o in bpy.data.objects if o.type == "ARMATURE"]
        meshes = [o for o in bpy.data.objects if o.type == "MESH"]
        fh.write("meshes: %s\n" % [m.name for m in meshes])
        dump_actions(fh)
        for a in arms:
            # evaluate mid-action
            scene = bpy.context.scene
            if bpy.data.actions:
                act = bpy.data.actions[0]
                frames = []
                for fc in act.fcurves:
                    for kp in fc.keyframe_points:
                        frames.append(kp.co[0])
                if frames:
                    mid = 0.5 * (min(frames) + max(frames))
                    scene.frame_set(int(mid))
                    fh.write("evaluated frame %d\n" % int(mid))
            dump_arm(anim, a, fh)

print("WROTE", OUT)
