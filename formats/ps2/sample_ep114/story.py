"""EP114 The N+1 Storm - PS2 cutscene (27.4 s, 4 shots). Built on the EP24 v2 office set + _shared helpers.

Run: blender -b --factory-startup -P story.py -- out build|preview|final
Sam and Mia stand (left wall / window); Ravi stands at the water cooler; Leo sits behind the desk.
"""
import bpy, sys, os, math, json
from mathutils import Vector

SKILL = os.environ.get("PS2_SKILL", os.path.expanduser("~/.claude/skills/ps2-story-shorts"))
HERE = os.path.dirname(os.path.abspath(__file__))
SHARED = "/Users/abhipro/Developer/Github/blox-office/pipelines/blender/ps2_pilot/_shared"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
sys.path.insert(0, SHARED)
import kit
import os as _os
TILT = float(_os.environ.get('PS2_TILT', '0.15'))   # framing polish: look-point shift for singles (m)

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT, MODE = (argv + ["out", "build"])[:2]
END = json.load(open(os.path.join(HERE, "timeline.json")))["end"]
kit.setup(end_t=END, out_dir=os.path.join(HERE, OUT), mode=MODE, aspect="9:16", resolution=(1080, 1920))
from kit import *  # noqa
import ps2, stage, sets
_w, _d = stage.FRAMING['medium']
stage.FRAMING['medium'] = (_w, _d + TILT)
from punch_in import punch_in
stage.load_timeline(os.path.join(HERE, "timeline.json"))

load_library(os.path.join(SKILL, "assets", "animations", "UAL1_Standard.glb"))
CLIPS = ["Idle_Loop", "Walk_Loop", "Sitting_Idle_Loop", "Sitting_Talk_Loop", "Talk_Loop", "Argue_Loop",
         "Head_No", "Shrug", "Angry_Point"]
sets.cast({"Leo": "boss", "Sam": "office_guy", "Mia": "businesswoman", "Ravi": "skater_guy"}, CLIPS)

# ---- set (same office as EP24 v2)
sets.room(-3.2, 3.2, -2.6, 4.6, height=2.8, wall=(0.70, 0.66, 0.56), floor=(0.24, 0.27, 0.33),
          doors=[("y0", -1.8, 1.05, 2.15)], windows=[("y1", 0.7, 2.8, 0.95, 2.3, "city_day")], name="Office")
sets.ceiling_panels(-3.2, 3.2, -2.6, 4.6, step=(2.4, 2.4), energy=55)
sets.room(-10.0, 4.0, -12.0, -2.6, height=2.8, wall=(0.68, 0.66, 0.60), floor=(0.24, 0.27, 0.33),
          doors=[("y1", -1.8, 1.05, 2.15)], name="Open")
sets.ceiling_panels(-10.0, 4.0, -12.0, -2.6, step=(2.8, 2.8), energy=55)
sets.lib_prop("office_desk", (0.0, 2.25, 0), rot_deg=180)
g_objs, _ = sets.lib_prop("office_chair", (-0.25, 3.05, 0), rot_deg=0)
SEAT_B = measure_seat(g_objs, (-0.25, 3.05, 0), 0)
sets.lib_prop("filing_cabinet", (2.95, 1.0, 0), rot_deg=-90)
sets.lib_prop("filing_cabinet", (2.95, 1.45, 0), rot_deg=-90)
sets.lib_prop("office_plant", (-2.75, 4.15, 0))
sets.lib_prop("office_plant", (2.8, 4.15, 0), size=1.2)
sets.lib_prop("water_cooler", (-2.9, 0.4, 0), rot_deg=90)
import sys as _s; _s.path.insert(0, "/Users/abhipro/Developer/Github/blox-office/pipelines/blender/ps2_pilot/batch")
import zones as _zones
_zones.apply_zone("dev_floor")

# ---- people
stage.sit("Leo", 0, SEAT_B, yaw=0)
LEO_H = stage.head("Leo")
SAM = (-2.2, 2.5, 0)
MIA = (1.95, 3.6, 0)
RAVI = (-2.1, 0.4, 0)
stage.place("Sam", 0, SAM, look=LEO_H)
stage.place("Mia", 0, MIA, look=LEO_H)
stage.place("Ravi", 0, RAVI, look=LEO_H)

# ================================================================== shots (generated: one shot per line)
stage.single("s01", "Mia", size="medium", side=-15, push=0.10)
stage.single("s02", "Sam", size="medium", side=-15, push=0.10)
punch_in(bpy.context.scene.camera, 4.490, 5.390, 28, 31, hold_to=stage.span("s02")[1])
stage.single("s03", "Leo", size="medium", side=-15, push=0.10)
stage.single("s04", "Sam", size="medium", side=-15, push=0.10)
punch_in(bpy.context.scene.camera, 11.012, 11.912, 28, 31, hold_to=stage.span("s04")[1])
stage.single("s05", "Ravi", size="medium", side=-15, push=0.10)
stage.single("s06", "Leo", size="medium", side=-15, push=0.10)
punch_in(bpy.context.scene.camera, 18.666, 19.566, 28, 31, hold_to=stage.span("s06")[1])
stage.single("s07", "Mia", size="medium", side=-15, push=0.10)
stage.single("s08", "Sam", size="medium", side=-15, push=0.10)
punch_in(bpy.context.scene.camera, 25.451, 26.351, 28, 31, hold_to=stage.span("s08")[1])

def gesture(name, clip, t, back, shot_end, scale=1.0):
    act(name, clip, t, blend=0.25, scale=scale)
    act(name, back, shot_end, blend=0.0)

# ---- gestures (Mixamo) on the line, back to rest at the shot end
gesture("Mia", "Talk_Loop", 0.300, "Idle_Loop", stage.span("s01")[1])
gesture("Sam", "Talk_Loop", 4.490, "Idle_Loop", stage.span("s02")[1])
gesture("Leo", "Sitting_Talk_Loop", 7.616, "Sitting_Idle_Loop", stage.span("s03")[1])
gesture("Sam", "Talk_Loop", 11.012, "Idle_Loop", stage.span("s04")[1])
gesture("Ravi", "Talk_Loop", 14.125, "Idle_Loop", stage.span("s05")[1])
gesture("Leo", "Sitting_Talk_Loop", 18.666, "Sitting_Idle_Loop", stage.span("s06")[1])
gesture("Mia", "Talk_Loop", 22.352, "Idle_Loop", stage.span("s07")[1])
gesture("Sam", "Talk_Loop", 25.451, "Idle_Loop", stage.span("s08")[1])

import sys as _s2; _s2.path.insert(0, '/Users/abhipro/Developer/Github/blox-office/pipelines/blender/ps2_pilot/_shared')
import transitions as _tr
_tr.apply_cut_whip_fov(bpy.context.scene.camera, [4.49, 7.616, 11.012, 14.125, 18.666, 22.352, 25.451], base_lens=36.0, punch_lens=40.0, window_s=0.16)

# ---- the joke: a typing "..." above the speaker's head; Ravi's swells into boulders; Mia's reply pops up
_sc = bpy.context.scene
_grey = kit.mat("DotGrey", (0.16, 0.17, 0.21), rough=0.7)
_white = kit.mat("DotWhite", (0.95, 0.96, 1.0), rough=0.4)
_green = kit.mat("ReplyGreen", (0.10, 0.75, 0.30), rough=0.5)
def _f(t):
    return int(round(t * 30)) + 1
def _vis(o, t0, t1):
    for t, hide in ((0, True), (t0, False), (t1, True)):
        o.hide_render = hide; o.keyframe_insert("hide_render", frame=_f(t))
        o.hide_viewport = hide; o.keyframe_insert("hide_viewport", frame=_f(t))
    for layer in o.animation_data.action.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                for fc in bag.fcurves:
                    for k in fc.keyframe_points:
                        k.interpolation = "CONSTANT" if fc.data_path.startswith("hide") else "LINEAR"
def _above(who, shot, lift):
    t0, t1 = stage.span(shot)
    _sc.frame_set(_f((t0 + t1) / 2))
    m = _sc.camera.matrix_world
    return stage.head(who) + Vector((0, 0, lift)), m.to_3x3() @ Vector((1, 0, 0)), m.to_euler()
def dots(who, shot, t0, t1, mat, size=(0.035, 0.035), lift=0.34):
    base, right, _ = _above(who, shot, lift)
    for i in (-1, 0, 1):
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1, location=(0, 0, 0))
        o = bpy.context.object
        o.data.materials.append(mat)
        for fr in range(_f(t0), _f(t1) + 1):   # keyed per frame: the build steps all keys
            r = size[0] + (size[1] - size[0]) * min(1.0, (fr - _f(t0)) / max(1, _f(t1 - 1.4) - _f(t0)))
            o.scale = (r, r, r); o.keyframe_insert("scale", frame=fr)
            o.location = base + right * i * r * 2.5 + Vector((0, 0, r - size[0])); o.keyframe_insert("location", frame=fr)
        _vis(o, t0, t1)
_S = {f"s{i:02d}": stage.span(f"s{i:02d}") for i in range(1, 9)}
dots("Mia", "s01", _S["s01"][0], stage.lines("s01")[0]["t"] + stage.lines("s01")[0]["d"], _white)
dots("Ravi", "s04", _S["s04"][0], _S["s04"][1], _white)
dots("Ravi", "s05", _S["s05"][0], _S["s05"][1], _grey, size=(0.04, 0.13))
dots("Ravi", "s06", _S["s06"][0], stage.lines("s06")[0]["t"] + stage.lines("s06")[0]["d"], _grey, size=(0.13, 0.13))
_base, _right, _rot = _above("Mia", "s07", 0.36)
bpy.ops.object.text_add(location=_base, rotation=_rot)
_txt = bpy.context.object
_txt.data.body = "Sounds good!"; _txt.data.size = 0.13; _txt.data.align_x = "CENTER"; _txt.data.extrude = 0.008
_txt.data.materials.append(_green)
_vis(_txt, stage.lines("s07")[0]["t"] + 0.6, _S["s07"][1])
_sc.frame_set(1)

# ---- look + checks + render
ps2.lights("office")
ps2.FOG.update(amount=0.0)
ps2.ps2ify(person_tris=None, prop_tris=6000, tex_px=1024)
stage.finish("ep114")
