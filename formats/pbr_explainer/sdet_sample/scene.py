"""N+1 queries vs one joined query, as a machine. blender -b --python scene.py -- [--sheet]"""
import bpy, json, math, os, sys
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "../../.."))
TEX = os.path.join(ROOT, "pipelines/blender/assets")
SHEET = "--sheet" in sys.argv
OUT = os.path.join(HERE, "sheet" if SHEET else "frames")
FPS, N = 30, 900
PX = -0.7                       # request pipe x
APP_Z, DB_TOP = 7.5, 1.7

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene

def mat(name, color, metal=0.0, rough=0.5, tex=None, scale=1.0, alpha=1.0, emit=None):
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Metallic"].default_value = metal; b.inputs["Roughness"].default_value = rough
    if tex:
        co = nt.nodes.new("ShaderNodeNewGeometry"); mp = nt.nodes.new("ShaderNodeMapping")
        mp.inputs["Scale"].default_value = (scale,) * 3
        nt.links.new(co.outputs["Position"], mp.inputs["Vector"])
        def img(f, data=False):
            n = nt.nodes.new("ShaderNodeTexImage"); n.image = bpy.data.images.load(os.path.join(TEX, tex, f))
            n.projection = "BOX"; n.projection_blend = 0.2
            if data: n.image.colorspace_settings.name = "Non-Color"
            nt.links.new(mp.outputs["Vector"], n.inputs["Vector"]); return n
        mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"
        mix.inputs[0].default_value = 1.0; mix.inputs[7].default_value = (*color, 1)
        nt.links.new(img("Diffuse.jpg").outputs["Color"], mix.inputs[6])
        nt.links.new(mix.outputs[2], b.inputs["Base Color"])
        nt.links.new(img("Rough.jpg", True).outputs["Color"], b.inputs["Roughness"])
        nm = nt.nodes.new("ShaderNodeNormalMap"); nm.inputs["Strength"].default_value = 0.6
        nt.links.new(img("nor_gl.jpg", True).outputs["Color"], nm.inputs["Color"])
        nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    if alpha < 1:
        b.inputs["Alpha"].default_value = alpha; m.surface_render_method = "BLENDED"
    if emit:
        b.inputs["Emission Color"].default_value = (*emit[0], 1); b.inputs["Emission Strength"].default_value = emit[1]
    return m

concrete = mat("concrete", (0.20, 0.23, 0.28), tex="wall_plaster", scale=0.35)
steel = mat("steel", (0.72, 0.76, 0.82), 1.0, 0.28)
dark = mat("dark", (0.07, 0.08, 0.10), 0.8, 0.45)
body = mat("body", (0.05, 0.16, 0.30), 0.7, 0.35)
glass = mat("glass", (0.45, 0.75, 0.90), 0.0, 0.08, alpha=0.14)
req = mat("req", (0.02, 0.35, 0.55), emit=((0.01, 0.35, 1.0), 0.6))
res = mat("res", (0.55, 0.30, 0.02), emit=((1.0, 0.32, 0.0), 0.6))
green = mat("green", (0.02, 0.45, 0.10), emit=((0.01, 1.0, 0.08), 0.6))
red = mat("red", (0.12, 0.0, 0.0), rough=0.6, emit=((1.0, 0.012, 0.0), 0.7))
off = mat("off", (0.10, 0.11, 0.14), 0.5, 0.5)
white = mat("white", (1, 1, 1), emit=((1, 1, 1), 1.3))
tab_a = mat("tab_a", (0.03, 0.30, 0.50), 0.3, 0.4, emit=((0.02, 0.45, 0.9), 0.5))
tab_b = mat("tab_b", (0.50, 0.28, 0.03), 0.3, 0.4, emit=((0.9, 0.45, 0.02), 0.5))

def link(o, m, parent=None):
    o.data.materials.append(m)
    if parent: o.parent = parent
    return o
def box(size, loc, m, parent=None, bevel=0.02):
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.object; o.data.transform(Matrix.Diagonal((*size, 1))); o.location = loc
    if bevel:
        md = o.modifiers.new("b", "BEVEL"); md.width = bevel; md.segments = 2
    return link(o, m, parent)
def cyl(r, d, loc, m, axis="z", parent=None, verts=48):
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=d, vertices=verts)
    o = bpy.context.object
    if axis == "x": o.data.transform(Matrix.Rotation(math.pi / 2, 4, "Y"))
    o.location = loc
    return link(o, m, parent)
def empty(loc=(0, 0, 0)):
    e = bpy.data.objects.new("e", None); sc.collection.objects.link(e); e.location = loc; return e
FONT = bpy.data.fonts.load("/System/Library/Fonts/Supplemental/Arial Bold.ttf")
def text(s, loc, size, m=white, parent=None):
    c = bpy.data.curves.new("t", "FONT"); c.body = s; c.size = size; c.font = FONT
    c.align_x = c.align_y = "CENTER"; c.extrude = 0.01; c.materials.append(m)
    o = bpy.data.objects.new("t", c); sc.collection.objects.link(o); o.location = loc
    o.rotation_euler.x = math.pi / 2
    if parent: o.parent = parent
    return o
def arrow(m):
    e = empty()
    cyl(0.07, 0.45, (0, 0, 0.10), m, parent=e)
    bpy.ops.mesh.primitive_cone_add(radius1=0.18, depth=0.30, vertices=32)
    o = bpy.context.object; o.rotation_euler.x = math.pi; o.location = (0, 0, -0.25); link(o, m, e)
    return e

# ---- room
box((12, 0.3, 24), (0, 1.3, 6), concrete, bevel=0)
box((12, 4, 0.4), (0, 0, -0.55), concrete, bevel=0)
for s in (-1, 1):
    for z in range(0, 12, 2):
        box((0.06, 0.06, 0.55), (s * 2.75, 1.0, z + 0.4), white)

# ---- app: the page of orders, one row per order
box((3.9, 0.5, 1.75), (0, 0.45, APP_Z + 0.9), body)
text("PAGE OF ORDERS", (0, 0.16, APP_Z + 1.6), 0.22)
rows = []
for i in range(8):
    x = -0.9 if i < 4 else 0.9; z = APP_Z + 1.24 - (i % 4) * 0.28
    box((1.6, 0.05, 0.2), (x, 0.17, z), dark)
    rows.append(box((1.48, 0.04, 0.13), (x, 0.12, z), res))

# ---- request pipe
cyl(0.30, APP_Z - 2.95, (PX, 0, (APP_Z + 2.95) / 2), glass)
for z in (2.95, 4.3, 5.7, APP_Z):
    cyl(0.35, 0.09, (PX, 0, z), steel)

# ---- connection pool: five slots
box((3.5, 0.5, 0.16), (0, 0.15, 2.0), dark)
slot_x = [-1.32, -0.66, 0.0, 0.66, 1.32]
slots = []
for x in slot_x:
    box((0.5, 0.3, 0.86), (x, 0.3, 2.52), dark)
    slots.append(box((0.34, 0.1, 0.70), (x, 0.1, 2.52), off))
text("CONNECTION POOL", (0, -0.14, 2.0), 0.16)

# ---- database
for k in range(3):
    cyl(1.55, 0.46, (0, 0.3, 0.02 + k * 0.54), body, verts=64)
    cyl(1.58, 0.05, (0, 0.3, 0.27 + k * 0.54), steel, verts=64)
text("DATABASE", (0, -1.31, 0.02), 0.26)

# ---- waiting line beside the pipe
box((1.15, 0.6, 0.1), (1.25, 0.1, 4.35), steel)
for x in (0.72, 1.78):
    box((0.07, 0.6, 2.35), (x, 0.1, 5.55), glass, bevel=0)
text("WAITING", (1.25, -0.22, 4.12), 0.18)
waiting = [box((0.42, 0.34, 0.23), (0, 0, 0), req) for _ in range(20)]

packets = [box((0.24, 0.22, 0.24), (0, 0, 0), req, bevel=0.05) for _ in range(30)]
answers = [box((0.20, 0.20, 0.20), (0, 0, 0), res, bevel=0.05) for _ in range(8)]

# ---- the fix: two tables that slide together, one capsule down, one big answer up
tables = []
for m, name in ((tab_a, "ORDERS"), (tab_b, "CUSTOMERS")):
    e = empty()
    for c in range(3):
        for r in range(3):
            box((0.27, 0.06, 0.17), ((c - 1) * 0.30, 0, (r - 1) * 0.21), m, e)
    text(name, (0, -0.05, 0.46), 0.15, white, e)
    tables.append(e)
capsule = empty(); box((0.5, 0.3, 0.62), (0, 0, 0), tab_a, capsule, 0.14); text("1\nQUERY", (0, -0.17, 0), 0.13, white, capsule)
bundle = empty()
for i in range(8):
    box((0.4, 0.3, 0.085), (0, 0, (i - 3.5) * 0.1), res, bundle)
a_down, a_up = arrow(green), arrow(green)
a_up.rotation_euler.y = math.pi

def tree(o):
    yield o
    for c in o.children: yield from tree(c)
def show(o, v):
    for x in tree(o): x.hide_render = not v
def ease(a, b, x):
    x = min(max((x - a) / (b - a), 0.0), 1.0); return x * x * (3 - 2 * x)
def track(keys, t):
    if t <= keys[0][0]: return keys[0][1]
    for (t0, v0), (t1, v1) in zip(keys, keys[1:]):
        if t <= t1: return v0 + (v1 - v0) * ease(t0, t1, t)
    return keys[-1][1]

# ---- schedule (seconds, from the word timing of the script)
ONE = [1.0, 2.6, 3.5, 4.3, 5.0]                       # the list query, then one per customer
FLOOD = [5.9 + i * 0.27 for i in range(16)]           # every order fires its own query
PILE_Z = [3.2 + i * 0.29 for i in range(14)]
SLOT_ON = [10.6, 11.1, 11.6, 12.0, 12.4]
WAIT = [15.6 + i * 0.17 for i in range(20)]
COOL = [27.0 + i * 0.16 for i in range(5)]
ROWS = [1.9, 3.3, 4.1, 4.9, 5.6]                      # rows 1..5 trickle in; all 8 land with the joined answer
ARRIVE = 25.9

# camera: (time, x, lowest z, highest z)
VIEW = [(0, 0, 0.0, 9.5), (5.4, 0, 0.0, 9.5), (6.0, -.35, 5.0, 9.4), (7.5, -.35, 5.0, 9.4), (8.3, -.35, 2.8, 7.6),
        (10.0, -.35, 2.8, 7.6), (10.8, 0, 1.2, 4.6), (14.8, 0, 1.4, 4.4), (15.7, .6, 4.0, 7.4), (18.9, .6, 3.6, 8.0),
        (19.7, 0, 3.0, 9.4), (20.8, 0, 3.0, 9.4), (21.4, 0, 0.0, 4.6), (23.0, 0, 0.0, 4.6), (23.8, 0, 0.0, 9.5), (30, 0, 0.0, 9.5)]
cam = bpy.data.cameras.new("cam"); cam.lens = 70; cam.sensor_fit = "VERTICAL"; cam.sensor_height = 36
co = bpy.data.objects.new("cam", cam); sc.collection.objects.link(co); sc.camera = co
co.rotation_euler = (math.pi / 2, 0, 0)

def state(t):
    drain = ease(27.0, 28.4, t)
    # single requests: down the pipe, answer back up
    for p in packets + answers: show(p, False)
    k = 0
    for t0 in ONE:
        d = (t - t0) / 0.8
        if 0 <= d < 1:
            show(packets[k], True); packets[k].location = (PX, -0.05, APP_Z - d * (APP_Z - 2.9)); k += 1
        u = (t - t0 - 0.75) / 0.7
        if 0 <= u < 1 and t0 < 5:
            a = answers[ONE.index(t0)]; show(a, True); a.location = (PX + 0.42, -0.2, 2.9 + u * (APP_Z - 2.9))
    # flood: each falls to the top of the pile and stays until the fix
    for i, t0 in enumerate(FLOOD[:len(PILE_Z)]):
        if t0 <= t < 21.2:
            p = packets[8 + i]; show(p, True)
            d = min(1.0, (t - t0) / 0.9)
            z = APP_Z - d * d * (APP_Z - PILE_Z[i])
            p.location = (PX + 0.04 * math.sin(i * 2.1), -0.05, z - 0.2 * ease(19.4, 21.2, t) * i)
            show(p, z - 0.2 * ease(19.4, 21.2, t) * i > 3.0)
    for i, s in enumerate(slots):
        on = SLOT_ON[i] <= t < COOL[i]
        s.data.materials[0] = red if on else (green if COOL[i] <= t < 28.6 else off)
        s.location.x = slot_x[i] + (math.sin(t * 40 + i) * 0.012 if on and t > 13.0 else 0)
    # waiting line: stacks two wide, then overflows
    for i, w in enumerate(waiting):
        vis = WAIT[i] <= t
        d = ease(WAIT[i], WAIT[i] + 0.25, t)
        if i < 14:
            x, z = 1.0 + (i % 2) * 0.5, 4.52 + (i // 2) * 0.28
            pos = Vector((x, -0.1, z + (1 - d) * 0.8))
        else:                                          # spills over the rim and drops
            a = t - WAIT[i]
            pos = Vector((1.25 + (i - 16.5) * 0.12 + 0.55 * min(a, 1.2), -0.35, 6.7 - 1.9 * a * a))
            vis = vis and pos.z > -0.2
        out = ease(27.0 + (19 - i) * 0.04, 27.5 + (19 - i) * 0.04, t)
        pos = pos.lerp(Vector((PX, -0.1, 4.4)), out)
        show(w, vis and out < 1); w.location = pos
        w.rotation_euler.y = (t - WAIT[i]) * 3 if i >= 14 and t > WAIT[i] else 0
    # join
    join = ease(21.2, 22.0, t)
    for s, tb in zip((-1, 1), tables):
        show(tb, 20.6 <= t < 26.6); tb.location = (s * (1.55 - 1.05 * join), -1.55, 1.15)
    q = (t - 20.9) / 1.6
    show(capsule, 0 <= q < 1); capsule.location = (PX, -0.55, APP_Z - ease(0, 1, q) * (APP_Z - 2.1))
    b = ease(23.8, ARRIVE, t)
    show(bundle, 23.8 <= t < ARRIVE); bundle.location = (0.1, -1.0, 1.9 + b * (APP_Z + 0.6 - 1.9))
    show(a_down, 21.3 <= t < 23.0); a_down.location = (PX + 0.75, -0.6, 3.4 + 0.08 * math.sin(t * 8))
    show(a_up, 24.0 <= t < 25.9); a_up.location = (0.85, -1.0, bundle.location.z)
    # page rows
    for i, r in enumerate(rows):
        lit = (i < len(ROWS) and t >= ROWS[i]) or t >= ARRIVE
        show(r, lit and t < 29.2 + i * 0.04)
    x = track([(k[0], k[1]) for k in VIEW], t)
    lo = track([(k[0], k[2]) for k in VIEW], t); hi = track([(k[0], k[3]) for k in VIEW], t)
    h = (hi - lo) * 1920 / 1360
    co.location = (x, -(h * cam.lens / cam.sensor_height), hi + 0.035 * h - h / 2)

w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
nt = w.node_tree; bg = nt.nodes["Background"]
env = nt.nodes.new("ShaderNodeTexEnvironment")
env.image = bpy.data.images.load(os.path.join(ROOT, "assets/3d/hdri/studio_small_09_1k.hdr"))
nt.links.new(env.outputs["Color"], bg.inputs["Color"]); bg.inputs["Strength"].default_value = 0.5
def area(loc, e, color, size, rx):
    l = bpy.data.lights.new("a", "AREA"); l.energy = e; l.color = color; l.size = size
    o = bpy.data.objects.new("a", l); sc.collection.objects.link(o); o.location = loc; o.rotation_euler = rx
area((-3.0, -5.0, 8.5), 500, (1.0, 0.93, 0.82), 3.0, (math.radians(68), 0, math.radians(-30)))
area((3.5, -4.0, 3.0), 260, (0.62, 0.76, 1.0), 3.0, (math.radians(92), 0, math.radians(40)))

sc.render.engine = "BLENDER_EEVEE"; sc.render.fps = FPS
sc.render.resolution_x, sc.render.resolution_y = 1080, 1920
sc.render.resolution_percentage = 50 if SHEET else 100
sc.eevee.taa_render_samples = 24
try: sc.eevee.use_raytracing = True
except Exception: pass
sc.view_settings.view_transform = "AgX"; sc.view_settings.look = "AgX - Medium High Contrast"
ng = bpy.data.node_groups.new("Comp", "CompositorNodeTree"); sc.compositing_node_group = ng
ng.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
rl = ng.nodes.new("CompositorNodeRLayers"); gl = ng.nodes.new("CompositorNodeGlare"); go = ng.nodes.new("NodeGroupOutput")
for k, v in (("Type", "Fog Glow"), ("Threshold", 1.2), ("Strength", 0.45), ("Size", 0.55)):
    gl.inputs[k].default_value = v
ng.links.new(rl.outputs["Image"], gl.inputs["Image"]); ng.links.new(gl.outputs[0], go.inputs[0])

sys.path.insert(0, os.path.join(ROOT, "pipelines/blender/ps2_pilot/_shared")); sys.dont_write_bytecode = True
from scene_audit import audit_scene
state(0); print("AUDIT", json.dumps(audit_scene()))
json.dump({"clicks": ONE + FLOOD + WAIT + [20.9, ARRIVE],
           "load": [ease(6, 14, i / FPS) * (1 - ease(21.5, 27.5, i / FPS)) for i in range(N)]},
          open(os.path.join(HERE, "events.json"), "w"))
times = [2.9, 6.9, 9.4, 14.0, 18.4, 21.9, 24.9, 26.4, 28.4]
jobs = list(enumerate(times)) if SHEET else [(i, i / FPS) for i in range(N)]
os.makedirs(OUT, exist_ok=True)
for i, t in jobs:
    state(t); sc.render.filepath = os.path.join(OUT, f"f_{i:04d}.png"); bpy.ops.render.render(write_still=True)
print("DONE", len(jobs))
