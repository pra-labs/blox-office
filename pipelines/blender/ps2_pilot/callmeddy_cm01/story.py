"""callmeddy cm01 "Evening Rush Token 14" - PS2 contact-sheet pilot (ps2-story-shorts skill).

Timing is the locked cm01 VO (preview/vo_timing.json, copied into timeline.json). Nothing here is voiced: the
VO and captions come from the episode pack at mux time (see MUX_CHECK.md).

Cast (cast.json role -> closest bundled library rig):
  Priya       front-desk receptionist, bun, headset        -> businesswoman (dark hair up, blazer; closest bun)
  DoctorSahab senior doctor, grey hair, glasses, coat      -> boss (grey, heavyset, shirt + tie; no coat)
  Ramesh      queue runner / compounder, moustache, clipboard -> office_guy (light-blue shirt, khakis; no moustache)
  Sunita      caller / patient, ponytail, phone in hand    -> young_woman (ponytail, phone-hand pose only idle/talk)
  (extra)     background patient on a chair                -> mom

Run: blender -b --factory-startup -P story.py -- out build|preview|final
     PS2_SKILL=<agent-workspace>/skills/ps2-story-shorts is picked up from the default path if the skill is installed there.
"""
import bpy, sys, os, json, math
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view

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
CLIPS = ["Idle_Loop", "Walk_Loop", "Sitting_Idle_Loop", "Talk_Loop", "Argue_Loop"]
sets.cast({"Priya": "businesswoman", "DoctorSahab": "boss", "Ramesh": "office_guy", "Sunita": "young_woman"}, CLIPS)
sets.cast({"Patient": "mom"}, ["Sitting_Idle_Loop"])
for n in ["Priya", "DoctorSahab", "Ramesh", "Sunita"]:
    away(n, 0)

# ---- clinic reception (metres). Room x[-3.2, 3.2] y[-2.8, 4.0]. Consult door in the back wall (+Y).
# room is larger than the clinic so every wide camera sits INSIDE the walls (no grey void at the frame edges)
CLINIC = sets.room(-8.0, 8.0, -6.0, 8.0, height=2.8, wall=(0.74, 0.70, 0.62), floor=(0.30, 0.30, 0.34),
                   doors=[("y1", -1.6, 1.0, 2.2)], windows=[("x0", 0.6, 2.4, 0.95, 2.3, "city_day")], name="Clinic")
sets.ceiling_panels(-8.0, 8.0, -6.0, 8.0, step=(3.0, 3.0), energy=55)
# reception counter: plain box, no CRT (the CRT sat in front of the customers' sightlines)
_cn = bpy.ops.mesh.primitive_cube_add(size=1, location=(0.0, 0.6, 0.5)); _cn = bpy.context.object
_cn.name = "Counter"; _cn.scale = (1.1, 0.25, 0.5); _cn.data.materials.append(kit.mat("Counter", (0.55, 0.37, 0.22), rough=0.6))
# CallMeddy token board on the back wall, behind Priya: 13 until the 16.92 s token jump, 14 after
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
def _show_from_to(o, show_until=None, show_from=None):
    """keyframe render visibility: visible before show_until, or visible from show_from (token jump at 16.92 s)"""
    if show_until is not None:
        for f, v in ((1, True), (F(show_until) - 1, True), (F(show_until), False)):
            o.hide_render = not v; o.keyframe_insert("hide_render", frame=f)
    else:
        for f, v in ((1, False), (F(show_from) - 1, False), (F(show_from), True)):
            o.hide_render = not v; o.keyframe_insert("hide_render", frame=f)
_show_from_to(B13, show_until=16.92)
_show_from_to(B14, show_from=16.92)
sets.lib_prop("water_cooler", (2.9, 3.2, 0), rot_deg=-90)                      # chai stand stand-in
sets.lib_prop("filing_cabinet", (2.9, 1.2, 0), rot_deg=-90)
sets.lib_prop("office_plant", (-2.8, 3.4, 0))
PAT_CH, _ = sets.lib_prop("office_chair", (-2.2, 0.4, 0), rot_deg=180)         # waiting chair, faces +Y
PAT_SEAT = measure_seat(PAT_CH, (-2.2, 0.4, 0), 180)

# ---- people
PRIYA = (0.0, 1.75, 0)
SUNITA = (0.0, -0.55, 0)
RAMESH = (2.3, 2.3, 0)
SAHAB = (-1.6, 3.3, 0)
stage.place("Priya", "s01_open", PRIYA, yaw=0)                                 # faces -Y, over the counter
stage.place("Sunita", "s01_open", SUNITA, yaw=180)                             # queue, faces +Y
stage.place("Ramesh", "s01_open", RAMESH, look=(0.0, 0.8, 1.0))
stage.place("DoctorSahab", "s01_open", SAHAB, yaw=0)
stage.sit("Patient", "s01_open", PAT_SEAT, yaw=180)

# talk / gesture windows (cm01 VO times)
act("Priya", "Talk_Loop", 4.6, 6.5); act("Priya", "Idle_Loop", 6.5)            # "Phone ek, do, teen!"
act("Sunita", "Talk_Loop", 6.9, 11.2); act("Sunita", "Idle_Loop", 11.3)        # caller
act("Priya", "Talk_Loop", 16.9, 18.5); act("Priya", "Idle_Loop", 18.6)         # Token 14 booked!

# ================================================================== shots (cm01 timing)
# s01 establishing: counter, queue, consult door, chai stand
stage.wide("s01_open", center=(0.0, 1.0, 1.0), dist=6.2, height=1.4, lens=27, keep=("Priya", "Sunita", "DoctorSahab"))
# s02 crowd: slightly off-axis wide, waiting chair in frame
stage.wide("s02_crowd", center=(-0.6, 0.9, 1.0), dist=6.6, height=1.4, lens=27, from_yaw=28, keep=("Priya", "Sunita", "Patient"))
# s03 receptionist answers the phones
stage.single("s03_phones", "Priya", size="medium", side=-12, lens=36)
# s04 caller over Priya's shoulder onto Sunita (Sunita faces +Y, Priya faces -Y: shot from behind Priya)
stage.ots("s04_caller", listener="Priya", speaker="Sunita")
# s05 notebook search, Priya's head down-left
stage.single("s05_notebook", "Priya", size="medium", side=20, lens=36)
# s06 Token 14 booked: close on Priya
stage.single("s06_token", "Priya", size="close", side=-15, lens=40)
# s07 WhatsApp confirmation: Sunita from her front (+Y side)
stage.single("s07_whatsapp", "Sunita", size="medium", side=0, lens=36)
# s08 counter calm: wide from the chai side
stage.wide("s08_calm", center=(0.0, 1.0, 1.0), dist=5.8, height=1.4, lens=27, from_yaw=-22, keep=("Priya", "Ramesh", "Patient"))
# s09 brand beat: wide hold, slow push (chip lives in the top safe area; cam must keep heads out of it)
stage.wide("s09_brand", center=(0.0, 1.0, 1.0), dist=5.4, height=1.4, lens=27, push=0.15, keep=("Priya", "Ramesh"))

# ---- look
ps2.lights("office")
ps2.FOG.update(amount=0.0)
ps2.ps2ify(person_tris=None, prop_tris=6000, tex_px=1024)   # characters never decimated


# ---- caption / brand band check (from episode captions.ass, 1080x1920 PlayRes)
#   Default style: alignment 2, MarginV 300, 80 px font, up to 2 lines -> top-down band 0.744..0.844 of frame height.
#   Brand chip:   alignment 8, MarginV 190, 58 px font -> 0.099..0.135.
CAP_BAND = (0.744, 0.844)
CHIP_BAND = (0.099, 0.135)
CAST = ["Priya", "DoctorSahab", "Ramesh", "Sunita", "Patient"]


def _proj(scene, cam, p):
    """world point -> (x, top-down y, depth). depth < 0 means behind the camera."""
    v = world_to_camera_view(scene, cam, p)
    return v.x, 1 - v.y, v.z


def band_report():
    sc = bpy.context.scene; cam = sc.camera
    fps = sc.render.fps / sc.render.fps_base
    print("BAND  caption band top-down", CAP_BAND, " brand chip", CHIP_BAND)
    rows = []
    for s in stage.ORDER:
        t0, t1 = stage.span(s)
        sc.frame_set(int(round(((t0 + t1) / 2) * fps)) + 1)
        bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get()
        for n in CAST:
            if n not in kit.BODY:
                continue
            obj = kit.BODY[n].evaluated_get(dg)
            pts = [obj.matrix_world @ Vector(c) for c in obj.bound_box]
            zt = max(p.z for p in pts); cx = sum(p.x for p in pts) / 8; cy = sum(p.y for p in pts) / 8
            hx, htop, hd = _proj(sc, cam, Vector((cx, cy, zt)))
            _, hbot, _ = _proj(sc, cam, Vector((cx, cy, zt - 0.13 * kit.HEIGHT[n])))   # ~head height
            _, bot, bd = _proj(sc, cam, Vector((cx, cy, min(p.z for p in pts))))
            if hd <= 0 or not (0.0 <= hx <= 1.0 and 0.0 <= htop <= 1.0):
                continue                                         # behind camera or head out of frame
            cap_head = max(0.0, min(hbot, CAP_BAND[1]) - max(htop, CAP_BAND[0]))
            cap_body = max(0.0, min(bot, CAP_BAND[1]) - max(htop, CAP_BAND[0])) if bd > 0 else 0.0
            chip = max(0.0, min(hbot, CHIP_BAND[1]) - max(htop, CHIP_BAND[0]))
            print(f"BAND  {s:13s} {n:12s} head_y=[{htop:.3f},{hbot:.3f}] head_in_caption={cap_head > 0} "
                  f"head_in_chip={chip > 0} body_bottom={bot:.3f} body_in_caption={cap_body > 0}")
            rows.append((s, n, cap_head, chip, cap_body))
    print("BAND  visible heads overlapping caption band or brand chip:",
          sum(1 for r in rows if r[2] > 0 or r[3] > 0), "of", len(rows))
    print("BAND  visible bodies overlapping caption band (legs/hips in wide shots):",
          sorted({r[0] for r in rows if r[4] > 0}))


# the check runs in build/preview mode before stage.finish() renders anything
band_report()
stage.finish("callmeddy_cm01")
