"""EP201 The N+1 Storm - PS2 cutscene (27.4 s, 4 shots). Built on the EP24 v2 office set + _shared helpers.

Run: blender -b --factory-startup -P story.py -- out build|preview|final
Sam and Mia stand (left wall / window); Ravi stands at the water cooler; Leo sits behind the desk.
"""
import bpy, sys, os, math, json
from mathutils import Vector

SKILL = os.environ.get("PS2_SKILL", os.path.expanduser("~/.claude/skills/ps2-story-shorts"))
HERE = os.path.dirname(os.path.abspath(__file__))
SHARED = os.path.join(HERE, "..", "_shared")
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
sets.cast({"Leo": "grandma", "Sam": "old_man", "Mia": "office_guy", "Ravi": "young_woman"}, CLIPS)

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
import sys as _s; _s.path.insert(0, "/Users/abhipro/Developer/Github/blox-office/formats/ps2/batch")
import zones as _zones
_zones.apply_zone("pantry_cooler")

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
stage.single("s02", "Ravi", size="medium", side=-15, push=0.10)
punch_in(bpy.context.scene.camera, 2.794, 3.694, 28, 31, hold_to=stage.span("s02")[1])
stage.single("s03", "Mia", size="medium", side=-15, push=0.10)
stage.single("s04", "Sam", size="medium", side=-15, push=0.10)
punch_in(bpy.context.scene.camera, 7.970, 8.870, 28, 31, hold_to=stage.span("s04")[1])
stage.single("s05", "Mia", size="medium", side=-15, push=0.10)
stage.single("s06", "Ravi", size="medium", side=-15, push=0.10)
punch_in(bpy.context.scene.camera, 15.062, 15.962, 28, 31, hold_to=stage.span("s06")[1])
stage.single("s07", "Leo", size="medium", side=-15, push=0.10)
stage.single("s08", "Sam", size="medium", side=-15, push=0.10)
punch_in(bpy.context.scene.camera, 20.885, 21.785, 28, 31, hold_to=stage.span("s08")[1])
stage.single("s09", "Mia", size="medium", side=-15, push=0.10)
stage.single("s10", "Ravi", size="medium", side=-15, push=0.10)
punch_in(bpy.context.scene.camera, 28.041, 28.941, 28, 31, hold_to=stage.span("s10")[1])
stage.single("s11", "Leo", size="medium", side=-15, push=0.10)
stage.single("s12", "Leo", size="medium", side=-15, push=0.10)
punch_in(bpy.context.scene.camera, 33.837, 34.737, 28, 31, hold_to=stage.span("s12")[1])
stage.single("s13", "Ravi", size="medium", side=-15, push=0.10)
stage.single("s14", "Mia", size="medium", side=-15, push=0.10)
punch_in(bpy.context.scene.camera, 39.120, 40.020, 28, 31, hold_to=stage.span("s14")[1])
stage.single("s15", "Leo", size="medium", side=-15, push=0.10)

def gesture(name, clip, t, back, shot_end, scale=1.0):
    act(name, clip, t, blend=0.25, scale=scale)
    act(name, back, shot_end, blend=0.0)

# ---- gestures (Mixamo) on the line, back to rest at the shot end
gesture("Mia", "Talk_Loop", 0.000, "Idle_Loop", stage.span("s01")[1])
gesture("Ravi", "Talk_Loop", 2.794, "Idle_Loop", stage.span("s02")[1])
gesture("Mia", "Talk_Loop", 5.568, "Idle_Loop", stage.span("s03")[1])
gesture("Sam", "Talk_Loop", 7.970, "Idle_Loop", stage.span("s04")[1])
gesture("Mia", "Talk_Loop", 11.970, "Idle_Loop", stage.span("s05")[1])
gesture("Ravi", "Talk_Loop", 15.062, "Idle_Loop", stage.span("s06")[1])
gesture("Leo", "Sitting_Talk_Loop", 17.939, "Sitting_Idle_Loop", stage.span("s07")[1])
gesture("Sam", "Talk_Loop", 20.885, "Idle_Loop", stage.span("s08")[1])
gesture("Mia", "Talk_Loop", 25.305, "Idle_Loop", stage.span("s09")[1])
gesture("Ravi", "Talk_Loop", 28.041, "Idle_Loop", stage.span("s10")[1])
gesture("Leo", "Sitting_Talk_Loop", 31.259, "Sitting_Idle_Loop", stage.span("s11")[1])
gesture("Leo", "Sitting_Talk_Loop", 33.837, "Sitting_Idle_Loop", stage.span("s12")[1])
gesture("Ravi", "Talk_Loop", 36.924, "Idle_Loop", stage.span("s13")[1])
gesture("Mia", "Talk_Loop", 39.120, "Idle_Loop", stage.span("s14")[1])
gesture("Leo", "Sitting_Talk_Loop", 41.727, "Sitting_Idle_Loop", stage.span("s15")[1])

import sys as _s2; _s2.path.insert(0, '/Users/abhipro/Developer/Github/blox-office/formats/ps2/_shared')
import transitions as _tr
_tr.apply_cut_whip_fov(bpy.context.scene.camera, [5.568, 11.97, 17.939, 25.305, 31.259, 36.924, 41.727], base_lens=36.0, punch_lens=40.0, window_s=0.16)

# ---- look + checks + render
ps2.lights("office")
ps2.FOG.update(amount=0.0)
ps2.ps2ify(person_tris=None, prop_tris=6000, tex_px=1024)
stage.finish("ep201")
