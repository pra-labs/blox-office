"""EP24 v2 - Midnight Cert Bomb, PS2 cutscene test (~26.6 s). Built from the Kevin office set (ps2-story-shorts).

Run: blender -b --factory-startup -P story.py -- out build|preview|final
Leo (boss) seated behind the desk; Sam by the left wall; Mia by the window; Ravi at the water cooler.
"""
import bpy, sys, os, math, json
from mathutils import Vector

SKILL = os.environ.get("PS2_SKILL", os.path.expanduser("~/.claude/skills/ps2-story-shorts"))
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(SKILL, "scripts"))
import kit

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT, MODE = (argv + ["out", "build"])[:2]
END = json.load(open(os.path.join(HERE, "timeline.json")))["end"]
kit.setup(end_t=END, out_dir=os.path.join(HERE, OUT), mode=MODE, aspect="9:16", resolution=(1080, 1920))
from kit import *  # noqa
import ps2, stage, sets
stage.load_timeline(os.path.join(HERE, "timeline.json"))

load_library(os.path.join(SKILL, "assets", "animations", "UAL1_Standard.glb"))
CLIPS = ["Idle_Loop", "Walk_Loop", "Sitting_Idle_Loop", "Sitting_Talk_Loop", "Talk_Loop", "Argue_Loop",
         "Head_No", "Shrug", "Angry_Point"]
sets.cast({"Leo": "boss", "Sam": "office_guy", "Mia": "businesswoman", "Ravi": "skater_guy"}, CLIPS)

# ---- set: the boss's office (Kevin build) + corridor behind the door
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

# ---- people
stage.sit("Leo", 0, SEAT_B, yaw=0)
LEO_H = stage.head("Leo")
SAM = (-2.2, 2.5, 0)
MIA = (1.95, 3.6, 0)
RAVI = (-2.1, 0.4, 0)
COP_LOOK = (0.0, 1.0, 0)
stage.place("Sam", 0, SAM, look=LEO_H)
stage.place("Mia", 0, MIA, look=LEO_H)
stage.place("Ravi", 0, RAVI, look=LEO_H)

# ================================================================== shots
# s01 hook: Sam mid-panic, Leo already looking at him (close on Sam)
stage.single("s01", "Sam", size="medium", side=-20)
# s02 Leo, seated, the question
stage.single("s02", "Leo", size="medium", side=-30)
# s03 Mia answers, by the window
stage.place("Mia", "s03", MIA, look=LEO_H)
stage.single("s03", "Mia", size="medium", side=10)
# s04 Leo points at the cooler
stage.place("Ravi", "s04", RAVI, look=LEO_H)
stage.single("s04", "Leo", size="close", side=-25)
# s05 Ravi, caught behind the cooler
stage.single("s05", "Ravi", size="close", side=15)
# s06 Mia, deadpan confession
stage.single("s06", "Mia", size="close", side=12, push=0.2)
# s07 Sam answers Mia (over her shoulder)
stage.single("s07", "Sam", size="medium", side=-15)
# s08 Mia, flat
stage.single("s08", "Mia", size="close", side=12)
# s09 Leo, the final twist line
stage.single("s09", "Leo", size="medium", side=-20, push=0.2)

# ---- gestures (Mixamo) on the line, back to rest on the next cut
def gesture(name, clip, t, back, shot_end, scale=1.0):
    act(name, clip, t, blend=0.25, scale=scale)
    act(name, back, shot_end, blend=0.0)

L = {s: stage.lines(s) for s in ["s01", "s02", "s03", "s04", "s05", "s06", "s07", "s08", "s09"]}
gesture("Sam", "Talk_Loop", L["s01"][0]["t"], "Idle_Loop", stage.span("s01")[1])
gesture("Leo", "Sitting_Talk_Loop", L["s02"][0]["t"], "Sitting_Idle_Loop", stage.span("s02")[1])
gesture("Mia", "Talk_Loop", L["s03"][0]["t"], "Idle_Loop", stage.span("s03")[1])
gesture("Leo", "Sitting_Talk_Loop", L["s04"][0]["t"], "Sitting_Idle_Loop", stage.span("s04")[1])
gesture("Ravi", "Shrug", L["s05"][0]["t"] + 0.2, "Idle_Loop", stage.span("s05")[1])
gesture("Mia", "Talk_Loop", L["s06"][0]["t"], "Idle_Loop", stage.span("s06")[1])
gesture("Sam", "Head_No", L["s07"][0]["t"], "Idle_Loop", stage.span("s07")[1])
gesture("Leo", "Sitting_Talk_Loop", L["s09"][0]["t"], "Sitting_Idle_Loop", END)

# ---- look + checks + render
ps2.lights("office")
ps2.FOG.update(amount=0.0)
ps2.ps2ify(person_tris=None, prop_tris=6000, tex_px=1024)
stage.finish("ep24_v2")
