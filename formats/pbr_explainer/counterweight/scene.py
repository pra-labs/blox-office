"""Elevator counterweight explainer. blender -b --python scene.py -- [--sheet]"""
import bpy, math, os, sys
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "../../.."))
TEX = os.path.join(ROOT, "pipelines/blender/assets")
SHEET = "--sheet" in sys.argv
OUT = os.path.join(HERE, "sheet" if SHEET else "frames")
RANGE = [int(v) for v in sys.argv[sys.argv.index("--frames") + 1:][:2]] if "--frames" in sys.argv else None
FPS, N, R, SZ = 30, 900, 0.85, 8.2
LX, RX = -0.85, 0.85

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene

def mat(name, color, metal=0.0, rough=0.5, tex=None, scale=1.0, alpha=1.0, emit=None):
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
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
dark = mat("dark", (0.09, 0.10, 0.12), 0.8, 0.45)
iron = mat("iron", (0.22, 0.23, 0.26), 0.9, 0.42)
brass = mat("brass", (0.90, 0.58, 0.16), 1.0, 0.32)
cable = mat("cable", (0.80, 0.82, 0.86), 1.0, 0.3)
glass = mat("glass", (0.35, 0.70, 0.85), 0.0, 0.08, alpha=0.20)
lamp = mat("lamp", (1, 1, 1), emit=((1.0, 0.82, 0.55), 6.0))
motor_m = mat("motor", (0.05, 0.22, 0.42), 0.6, 0.38, emit=((1.0, 0.012, 0.0), 0.0))
red = mat("red", (0.8, 0.03, 0.02), emit=((1.0, 0.02, 0.01), 1.0))
green = mat("green", (0.05, 0.8, 0.25), emit=((0.05, 1.0, 0.3), 3.0))
white = mat("white", (1, 1, 1), emit=((1, 1, 1), 1.6))
crate = mat("crate", (0.75, 0.45, 0.18), rough=0.7)
smoke_m = mat("smoke", (0.35, 0.35, 0.37), rough=1.0, alpha=0.22)

def link(o, m, parent=None):
    if m: o.data.materials.append(m)
    if parent: o.parent = parent
    return o

def box(size, loc, m, parent=None, bevel=0.02):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0))
    o = bpy.context.object
    for v in o.data.vertices: v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
    o.location = loc
    if bevel:
        md = o.modifiers.new("b", "BEVEL"); md.width = bevel; md.segments = 2
    return link(o, m, parent)

def cyl(r, d, loc, m, axis="z", parent=None, verts=48):
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=d, vertices=verts, location=(0, 0, 0))
    o = bpy.context.object
    if axis == "y": o.data.transform(__import__("mathutils").Matrix.Rotation(math.pi / 2, 4, "X"))
    if axis == "x": o.data.transform(__import__("mathutils").Matrix.Rotation(math.pi / 2, 4, "Y"))
    o.location = loc
    return link(o, m, parent)

def empty(name, loc=(0, 0, 0)):
    e = bpy.data.objects.new(name, None); sc.collection.objects.link(e); e.location = loc; return e

def text(s, loc, size, m, parent=None):
    c = bpy.data.curves.new("t", "FONT"); c.body = s; c.size = size; c.align_x = "CENTER"; c.align_y = "CENTER"
    c.extrude = 0.01
    f = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
    if os.path.exists(f): c.font = bpy.data.fonts.load(f)
    o = bpy.data.objects.new("t", c); sc.collection.objects.link(o); o.location = loc
    o.rotation_euler.x = math.pi / 2; c.materials.append(m)
    if parent: o.parent = parent
    return o

# shaft
box((10, 0.3, 22), (0, 1.35, 6), concrete, bevel=0)
box((10, 4, 0.4), (0, 0, -0.2), concrete, bevel=0)
for s in (-1, 1):
    box((1.4, 2.4, 22), (s * 3.1, 0.2, 6), concrete)
    for z in range(0, 11, 2):
        box((0.06, 0.06, 0.55), (s * 2.36, -0.9, z + 0.8), lamp)
for z in (2.6, 5.4):
    box((4.9, 0.12, 0.16), (0, 1.15, z), dark)
for x in (LX - 0.74, LX + 0.74, RX - 0.45, RX + 0.45):
    box((0.06, 0.09, 8.0), (x, 0.55, 4.0), dark, bevel=0.008)
# head beam
box((4.8, 0.35, 0.28), (0, 0.85, SZ), dark)

# sheave
sheave = empty("sheave", (0, 0, SZ))
cyl(R - 0.09, 0.40, (0, 0.045, 0), dark, "y", sheave)
for y, rr, m in ((-0.15, R + 0.01, brass), (0.045, R + 0.06, steel), (0.24, R + 0.07, brass)):
    cyl(rr, 0.045, (0, y, 0), m, "y", sheave)
cyl(R - 0.17, 0.02, (0, -0.17, 0), iron, "y", sheave)
for k in range(6):
    a = k * math.pi / 3
    s = box((0.13, 0.05, R * 1.45), (0, -0.2, 0), brass, sheave); s.rotation_euler.y = a
cyl(0.20, 0.12, (0, -0.22, 0), steel, "y", sheave)
cyl(0.09, 0.95, (0, 0.45, SZ), steel, "y")

# motor
motor = empty("motor", (1.68, 0.1, SZ))
cyl(0.47, 0.85, (0, 0.15, 0), motor_m, "y", motor)
for k in range(5):
    cyl(0.52, 0.05, (0, -0.12 + k * 0.14, 0), motor_m, "y", motor)
cyl(0.30, 0.12, (0, -0.33, 0), steel, "y", motor)
box((1.0, 0.8, 0.14), (0, 0.2, -0.58), dark, motor)
cyl(0.07, 1.7, (0.84, 0.62, SZ), steel, "x")
status = cyl(0.075, 0.04, (0, -0.41, 0), green, "y", motor)

# cabin (origin = cabin floor)
cab = empty("cab", (LX, -0.05, 0.3))
box((1.34, 1.0, 0.16), (0, 0, 0.08), dark, cab)
box((1.34, 1.0, 0.18), (0, 0, 1.95), steel, cab)
for x in (-0.64, 0.64):
    for y in (-0.47, 0.47):
        box((0.07, 0.07, 1.8), (x, y, 1.0), steel, cab)
    box((0.02, 0.88, 1.7), (x, 0, 1.0), glass, cab, 0)
box((1.22, 0.04, 1.7), (0, 0.47, 1.0), steel, cab)
box((0.9, 0.5, 0.03), (0, 0, 1.84), lamp, cab, 0)
il = bpy.data.lights.new("cabin", "AREA"); il.energy = 14; il.color = (1.0, 0.86, 0.65); il.size = 0.9
io = bpy.data.objects.new("cabin", il); sc.collection.objects.link(io); io.parent = cab; io.location = (0, 0, 1.8)
box((1.2, 0.05, 0.05), (0, -0.47, 0.95), brass, cab)
box((0.3, 0.3, 0.14), (0, 0, 2.11), dark, cab)

crates = [box((0.52, 0.5, h), (x, 0, 0), crate, cab, 0.03) for x, h in ((-0.29, 0.52), (0.29, 0.52), (-0.22, 0.44), (0.24, 0.40))]

# counterweight (origin = bottom)
cw = empty("cw", (RX, -0.05, 2.0))
for x in (-0.40, 0.40):
    box((0.07, 0.22, 1.62), (x, 0, 0.81), brass, cw)
box((0.87, 0.24, 0.09), (0, 0, 0.045), brass, cw)
box((0.87, 0.24, 0.09), (0, 0, 1.60), brass, cw)
box((0.22, 0.22, 0.12), (0, 0, 1.70), dark, cw)
plates = [box((0.73, 0.42, 0.165), (0, 0, 0.18 + k * 0.17), iron, cw, 0.025) for k in range(8)]
label = empty("label", (0, -0.4, 0.8)); label.parent = cw
box((1.05, 0.02, 0.84), (0, 0, 0), dark, label)
text("CABIN\n+ HALF\nLOAD", (0, -0.03, 0), 0.22, white, label)
clabel = empty("clabel", (0, -0.55, 2.42)); clabel.parent = cab
text("EMPTY CABIN", (0, 0, 0), 0.25, white, clabel)

# cables
def rope(x, y):
    return cyl(0.032, 1.0, (x, y, 0), cable, "z", verts=12)

def span(o, z0, z1):
    o.location.z = (z0 + z1) / 2; o.scale.z = max(z1 - z0, 0.001)

ys = (-0.05, 0.14)
lrope = [rope(LX, y) for y in ys]
rrope = [rope(RX, y) for y in ys]
arcs = []
for y in ys:
    c = bpy.data.curves.new("arc", "CURVE"); c.dimensions = "3D"; c.bevel_depth = 0.032
    sp = c.splines.new("POLY"); sp.points.add(40)
    for i in range(41):
        a = math.pi - math.pi * i / 40
        sp.points[i].co = (R * math.cos(a), y, SZ + R * math.sin(a), 1)
    o = bpy.data.objects.new("arc", c); sc.collection.objects.link(o); c.materials.append(cable); arcs.append(o)

def arrow(m):
    e = empty("arrow")
    cyl(0.07, 0.55, (0, 0, 0.45), m, "z", e)
    bpy.ops.mesh.primitive_cone_add(radius1=0.19, depth=0.34, vertices=32)
    o = bpy.context.object; o.rotation_euler.x = math.pi; o.location = (0, 0, 0.02); link(o, m, e)
    return e

a_cab, a_cw, a_mot = arrow(red), arrow(green), arrow(green)

puffs = []
for k in range(14):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=1)
    o = link(bpy.context.object, smoke_m); bpy.ops.object.shade_smooth(); puffs.append(o)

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
        if t <= t1:
            k = ease(t0, t1, t); return v0 + (v1 - v0) * k
    return keys[-1][1]

CAB = [(0, .3), (1.2, .3), (6.6, 1.5), (15.4, 1.5), (18.9, 1.0), (19.2, 1.0), (21.6, 3.1), (21.9, 3.1), (22.9, 2.9),
       (24.4, 2.9), (26.9, 3.6), (27.6, 4.1), (29.5, .3), (30, .3)]
# camera framing: (time, x centre, lowest z, highest z) of the part being explained
VIEW = [(0, 0, 0.0, 9.2), (3.2, 0, 0.0, 9.2), (4.3, -.45, 0.3, 5.6), (6.3, -.45, 0.6, 6.2), (7.2, 1.0, 6.2, 9.3),
        (9.4, 1.0, 6.2, 9.3), (10.2, 0, 4.6, 9.4), (12.1, 0, 4.6, 9.4), (13.0, .7, 2.8, 6.2), (15.3, .7, 2.8, 6.2),
        (16.3, 0, 0.6, 7.0), (18.9, 0, 0.6, 7.0), (19.8, 0, 0.0, 9.2), (21.5, 0, 0.0, 9.2), (22.3, -.55, 2.4, 6.2),
        (24.0, -.55, 2.4, 6.2), (24.9, .65, 5.6, 9.4), (26.7, .65, 5.6, 9.4), (27.8, 0, 0.0, 9.2), (30, 0, 0.0, 9.2)]

cam = bpy.data.cameras.new("cam"); cam.lens = 70; cam.sensor_fit = "VERTICAL"; cam.sensor_height = 36
co = bpy.data.objects.new("cam", cam); sc.collection.objects.link(co); sc.camera = co
co.rotation_euler = (math.pi / 2, 0, 0)  # level horizon

def frame_view(t):
    x = track([(k[0], k[1]) for k in VIEW], t)
    lo = track([(k[0], k[2]) for k in VIEW], t); hi = track([(k[0], k[3]) for k in VIEW], t)
    h = (hi - lo) * 1920 / 1360          # bottom ~480 px stay free for captions
    zc = hi + 0.035 * h - h / 2
    d = h * cam.lens / cam.sensor_height
    yaw = -math.radians(track([(0, 0), (9.4, 0), (10.2, 30), (12.1, 30), (13.0, 0), (24.0, 0), (24.9, 30), (26.7, 30), (27.6, 0)], t))
    co.location = (x + d * math.sin(yaw), -d * math.cos(yaw), zc)
    co.rotation_euler = (math.pi / 2, 0, yaw)

def state(t):
    z = track(CAB, t)
    stall = ease(6.6, 7.6, t) * (1 - ease(9.3, 10.2, t))
    shake = math.sin(t * 61) * 0.025 * stall
    cab.location = (LX + shake * .5, -0.05, z + abs(shake))
    has_cw = t >= 9.8
    drop = ease(9.8, 11.6, t)
    cwz = 5.2 - z
    cw.location.z = cwz
    show(cw, t >= 11.6)
    top = z + 2.15
    for o in lrope: span(o, top, SZ)
    for o in rrope:
        o.hide_render = not has_cw
        span(o, SZ - (SZ - (cwz + 1.7)) * drop, SZ)
    for o in arcs: o.hide_render = False
    sheave.rotation_euler.y = (z - 0.3) / R + (math.sin(t * 40) * .05 * stall)
    motor.location = (1.68 + shake, 0.1, SZ + shake)
    bs = motor_m.node_tree.nodes["Principled BSDF"]
    bs.inputs["Emission Strength"].default_value = 0.7 * stall
    bs.inputs["Base Color"].default_value = (*[a + (b - a) * stall for a, b in zip((0.05, 0.22, 0.42), (0.06, 0.015, 0.01))], 1)
    status.data.materials[0] = red if stall > .3 else green
    for k, p in enumerate(plates):
        s = 12.5 + k * 0.3
        show(p, t >= s)
        p.location = (0, 0, 0.18 + k * 0.17 + (1 - ease(s, s + .35, t)) * 1.3)
    show(label, 15.8 <= t < 19.0); show(clabel, 16.0 <= t < 19.0)
    for k, c in enumerate(crates):
        s = 21.8 + k * 0.28
        show(c, t >= s)
        base = 0.16 + c.dimensions.z / 2 + (0.52 if k >= 2 else 0)
        c.location.z = base + (1 - ease(s, s + .3, t)) * 0.9
    pulse = 1 + 0.07 * math.sin(t * 7)
    on_cab = 4.0 <= t < 6.7 or 22.7 <= t < 24.3
    show(a_cab, on_cab); a_cab.location = (LX, -0.8, z + 0.55); a_cab.scale = (pulse * (1.25 if t < 10 else 1.0),) * 3
    show(a_cw, 19.4 <= t < 21.6); a_cw.location = (RX, -0.6, cwz + 0.4); a_cw.scale = (pulse,) * 3
    show(a_mot, 24.8 <= t < 26.9); a_mot.location = (RX, -0.6, SZ - 1.45); a_mot.scale = (pulse * .7,) * 3
    for k, p in enumerate(puffs):
        a = (t * 0.9 + k / len(puffs)) % 1
        p.hide_render = not (7.3 <= t < 9.8)
        p.location = (1.68 + math.sin(k * 2.4) * (.15 + a * .35), -0.35, SZ + .4 + a * 1.1)
        p.scale = (0.06 + 0.16 * a,) * 3
    frame_view(t)

w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
nt = w.node_tree; bg = nt.nodes["Background"]
env = nt.nodes.new("ShaderNodeTexEnvironment")
env.image = bpy.data.images.load(os.path.join(ROOT, "assets/3d/hdri/studio_small_09_1k.hdr"))
nt.links.new(env.outputs["Color"], bg.inputs["Color"]); bg.inputs["Strength"].default_value = 0.55

def area(loc, e, color, size, rx):
    l = bpy.data.lights.new("a", "AREA"); l.energy = e; l.color = color; l.size = size
    o = bpy.data.objects.new("a", l); sc.collection.objects.link(o); o.location = loc; o.rotation_euler = rx

area((-3.0, -5.0, 8.5), 520, (1.0, 0.93, 0.82), 3.0, (math.radians(68), 0, math.radians(-30)))
area((3.5, -4.0, 3.0), 260, (0.62, 0.76, 1.0), 3.0, (math.radians(92), 0, math.radians(40)))
area((0.0, -0.6, 10.6), 180, (1.0, 0.85, 0.65), 2.0, (math.radians(25), 0, 0))

sc.render.engine = "BLENDER_EEVEE"; sc.render.fps = FPS
sc.render.resolution_x, sc.render.resolution_y = 1080, 1920
sc.render.resolution_percentage = 50 if SHEET else 100
sc.eevee.taa_render_samples = 24
try: sc.eevee.use_raytracing = True
except Exception: pass
sc.view_settings.view_transform = "AgX"
sc.view_settings.look = "AgX - Medium High Contrast"
ng = bpy.data.node_groups.new("Comp", "CompositorNodeTree"); sc.compositing_node_group = ng
ng.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
rl = ng.nodes.new("CompositorNodeRLayers"); gl = ng.nodes.new("CompositorNodeGlare"); go = ng.nodes.new("NodeGroupOutput")
for k, v in (("Type", "Fog Glow"), ("Threshold", 1.2), ("Strength", 0.45), ("Size", 0.55)):
    gl.inputs[k].default_value = v
ng.links.new(rl.outputs["Image"], gl.inputs["Image"]); ng.links.new(gl.outputs[0], go.inputs[0])

times = [1.5, 5.2, 8.4, 11.0, 14.2, 17.5, 23.3, 25.8, 28.0]
import json
sys.path.insert(0, os.path.join(ROOT, "pipelines/blender/ps2_pilot/_shared"))
from scene_audit import audit_scene
state(0)
print("AUDIT", json.dumps(audit_scene()))
json.dump([[track(CAB, i / FPS), ease(6.6, 7.6, i / FPS) * (1 - ease(9.3, 10.2, i / FPS))] for i in range(N)],
          open(os.path.join(HERE, "motion.json"), "w"))
span_ = range(RANGE[0], RANGE[1] + 1) if RANGE else range(N)
jobs = list(enumerate(times)) if SHEET else [(i, i / FPS) for i in span_]
os.makedirs(OUT, exist_ok=True)
for i, t in jobs:
    state(t)
    sc.render.filepath = os.path.join(OUT, f"f_{i:04d}.png")
    bpy.ops.render.render(write_still=True)
print("DONE", len(jobs))
