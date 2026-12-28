"""callmeddy cm01 v2 "Evening Rush Token 14" - dialogue-driven PS2 cutscene (ps2-story-shorts).

Dialogue, voices and timing: dialogue.json -> timeline.json / captions.json / vo.wav (ps2-story-shorts dialogue.py,
Kokoro). Cast = the four bundled rigs (no ForgeGUI): Priya=businesswoman, DoctorSahab=boss, Ramesh=office_guy,
Sunita=young_woman. Background patient = mom on the waiting chair.

Run: blender -b --factory-startup -P story.py -- out build|preview|final
Writes cues.json (SFX times for the mix). Overlays and captions are ffmpeg steps (see README.md).
"""
import bpy, sys, os, json, math
from mathutils import Vector

SKILL = os.environ.get("PS2_SKILL", os.path.expanduser("~/Developer/Github/agent-workspace/skills/ps2-story-shorts"))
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

# ---- cast
load_library(os.path.join(SKILL, "assets", "animations", "UAL1_Standard.glb"))
CLIPS = ["Idle_Loop", "Walk_Loop", "Sitting_Idle_Loop", "Talk_Loop", "Argue_Loop", "Shrug", "Head_No", "Angry_Point"]
sets.cast({"Priya": "businesswoman", "Sahab": "boss", "Ramesh": "office_guy", "Sunita": "young_woman"}, CLIPS)
sets.cast({"Patient": "mom"}, ["Sitting_Idle_Loop"])
for n in ["Priya", "Sahab", "Ramesh", "Sunita"]:
    away(n, 0)           # Sahab walks in at his line; the rest are placed at s01

# ---- clinic reception. Room is bigger than the clinic: every wide camera sits inside the walls (no grey void).
sets.room(-8.0, 8.0, -6.0, 8.0, height=2.8, wall=(0.74, 0.70, 0.62), floor=(0.30, 0.30, 0.34),
          doors=[("y1", -1.6, 1.0, 2.2)], windows=[("x0", 0.6, 2.4, 0.95, 2.3, "city_day")], name="Clinic")
sets.ceiling_panels(-8.0, 8.0, -6.0, 8.0, step=(3.0, 3.0), energy=55)
_cn = bpy.ops.mesh.primitive_cube_add(size=1, location=(0.0, 0.6, 0.5)); _cn = bpy.context.object
_cn.name = "Counter"; _cn.scale = (1.1, 0.25, 0.5); _cn.data.materials.append(kit.mat("Counter", (0.55, 0.37, 0.22), rough=0.6))
sets.lib_prop("filing_cabinet", (2.9, 1.2, 0), rot_deg=-90)
sets.lib_prop("water_cooler", (3.1, 5.6, 0), rot_deg=-90)
sets.lib_prop("office_plant", (-2.8, 3.4, 0))
PAT_CH, _ = sets.lib_prop("office_chair", (-2.2, 0.4, 0), rot_deg=180)
PAT_SEAT = measure_seat(PAT_CH, (-2.2, 0.4, 0), 180)


def _board(name, img_path):
    img = bpy.data.images.load(img_path); img.pack()
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree
    bsdf = nt.nodes["Principled BSDF"]; tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = img
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"]); nt.links.new(tex.outputs["Color"], bsdf.inputs["Emission Color"])
    bsdf.inputs["Emission Strength"].default_value = 0.6; bsdf.inputs["Roughness"].default_value = 0.4
    bpy.ops.mesh.primitive_plane_add(size=1, location=(0.0, 7.9, 1.9)); o = bpy.context.object
    o.name = name; o.rotation_euler = (math.radians(90), 0, 0); o.scale = (2.4, 1.2, 1); o.data.materials.append(m)
    return o


B13 = _board("TokenBoard13", os.path.join(HERE, "assets", "token_board_13.png"))
B14 = _board("TokenBoard14", os.path.join(HERE, "assets", "token_board_14.png"))

# ---- cue times (from the dialogue timeline) so the board, chime and ping stay in sync with the audio
TL = {s["name"]: s for s in json.load(open(os.path.join(HERE, "timeline.json")))["shots"]}
T_TOKEN = TL["s04_token"]["lines"][0]["t"] + 0.9          # "...booked"
T_PING = TL["s05_itni"]["lines"][0]["t"] + 1.9            # "WhatsApp"
json.dump({"phone_ring_triple": 0.0, "token_chime": round(T_TOKEN, 3), "whatsapp_ping": round(T_PING, 3)},
          open(os.path.join(HERE, "cues.json"), "w"), indent=1)


def _show(o, show_until=None, show_from=None):
    if show_until is not None:
        for f, v in ((1, True), (F(show_until) - 1, True), (F(show_until), False)):
            o.hide_render = not v; o.keyframe_insert("hide_render", frame=f)
    else:
        for f, v in ((1, False), (F(show_from) - 1, False), (F(show_from), True)):
            o.hide_render = not v; o.keyframe_insert("hide_render", frame=f)


_show(B13, show_until=T_TOKEN)
_show(B14, show_from=T_TOKEN)

# ---- people
PRIYA = (0.0, 1.75, 0)
SUNITA = (0.0, -0.55, 0)
RAMESH = (2.3, 2.3, 0)
SAHAB = (-1.2, 3.3, 0)
stage.place("Priya", "s01_hook", PRIYA, yaw=0)            # behind the counter, faces -Y
stage.place("Sunita", "s01_hook", SUNITA, yaw=180)        # customer side, faces +Y
stage.place("Ramesh", "s01_hook", RAMESH, look=(0.0, 0.8, 1.0))
stage.sit("Patient", "s01_hook", PAT_SEAT, yaw=180)
stage.place("Sahab", "s06_late", SAHAB, yaw=0)            # arrives late: hard cut in at his line


def gesture(name, clip, t, back, shot_end, scale=1.0):
    act(name, clip, t, blend=0.25, scale=scale)
    act(name, back, shot_end, blend=0.0)


def L(shot):
    return stage.lines(shot)[0]["t"]


def E(shot):
    return stage.span(shot)[1]


# ================================================================== shots
stage.wide("s01_hook", center=(0.0, 1.0, 1.0), dist=6.2, height=1.4, lens=27, keep=("Priya", "Sunita", "Ramesh", "Patient"))
stage.single("s02_minute", "Priya", size="medium", side=-12, lens=36)
stage.single("s03_number", "Ramesh", size="medium", side=-8, lens=36)
stage.single("s04_token", "Priya", size="close", side=-15, lens=40, push=0.2)           # slow push-in on the token
stage.single("s05_itni", "Sunita", size="medium", side=0, lens=36)
stage.single("s06_late", "Sahab", size="medium", side=-10, lens=36)
stage.single("s07_sahab", "Priya", size="close", side=10, lens=40, push=0.22)           # deadpan push-in
stage.single("s08_chai", "Ramesh", size="close", side=-10, lens=40, push=0.2)           # punchline push-in
stage.wide("s09_beat", center=(0.0, 1.0, 1.0), dist=5.4, height=1.4, lens=27, push=0.12, keep=("Priya", "Ramesh", "Sunita"))

# ---- gestures on the lines (Mixamo), back to rest on the cut
gesture("Sunita", "Talk_Loop", L("s01_hook"), "Idle_Loop", E("s01_hook"))
gesture("Priya", "Talk_Loop", L("s02_minute"), "Idle_Loop", E("s02_minute"))
gesture("Ramesh", "Talk_Loop", L("s03_number"), "Idle_Loop", E("s03_number"))
gesture("Priya", "Talk_Loop", L("s04_token"), "Idle_Loop", E("s04_token"))
gesture("Sunita", "Talk_Loop", L("s05_itni"), "Idle_Loop", E("s05_itni"))
gesture("Sahab", "Argue_Loop", L("s06_late"), "Idle_Loop", E("s06_late"))
gesture("Priya", "Head_No", L("s07_sahab") + 0.8, "Idle_Loop", E("s07_sahab"))
gesture("Ramesh", "Shrug", L("s08_chai") + 0.5, "Idle_Loop", E("s08_chai"))

# ---- look + checks + render
ps2.lights("office")
ps2.FOG.update(amount=0.0)
ps2.ps2ify(person_tris=None, prop_tris=6000, tex_px=1024)
stage.finish("callmeddy_cm01_v2")
