"""Render the six story keyframes in the Blender styles.
    blender -b --factory-startup -P render_styles.py -- <style,...> [frame,...]
Raw stills go to blender/raw/<style>/, timings to times/<style>.json. caption.py burns captions into frames/.
"""
import bpy, bmesh, colorsys, json, math, os, random, sys, time
from mathutils import Vector, Matrix, noise
from mathutils.bvhtree import BVHTree

M = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PBR = os.path.join(M, "..", "..", "formats", "blender_roblox", "assets")
argv = sys.argv[sys.argv.index("--") + 1:]
STYLES = argv[0].split(",")
FRAMES = [int(x) for x in argv[1].split(",")] if len(argv) > 1 else [1, 2, 3, 4, 5, 6]
SPEC = json.load(open(os.path.join(M, "cast_spec.json")))
RIG = {k: v["rig"] for k, v in SPEC["cast"].items()}
EYES = {"me": (-0.021, 0.021, 0.912), "alex": (-0.021, 0.018, 0.919),
        "maya": (-0.018, 0.028, 0.924), "owen": (-0.015, 0.018, 0.869)}
STYLE = ""
MATS = {}


def V(*a):
    return Vector(a)


def lin(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)


COL = {k: {n: lin(h) for n, h in v["colors"].items()} for k, v in SPEC["cast"].items()}


# ---------------------------------------------------------------- materials
def material(name, rgb, kind="matte", tex=None, emit=0.0, tile=None, rough=None):
    key = (name, STYLE, tuple(round(c, 4) for c in rgb), kind, tex.name if tex else "", emit)
    if key in MATS:
        return MATS[key]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    N, L = nt.nodes.new, nt.links.new
    out = N("ShaderNodeOutputMaterial")
    col = N("ShaderNodeRGB")
    col.outputs[0].default_value = (*rgb, 1)
    csock = col.outputs[0]
    if tex:
        t = N("ShaderNodeTexImage")
        t.image = tex
        if tile:
            co, mp = N("ShaderNodeTexCoord"), N("ShaderNodeMapping")
            mp.inputs["Scale"].default_value = (tile, tile, tile)
            L(co.outputs["Object"], mp.inputs["Vector"])
            L(mp.outputs[0], t.inputs["Vector"])
            t.projection = "BOX"
            t.projection_blend = 0.2
        csock = t.outputs["Color"]
    if emit:
        e = N("ShaderNodeEmission")
        e.inputs["Strength"].default_value = emit
        L(csock, e.inputs["Color"])
        L(e.outputs[0], out.inputs["Surface"])
    elif STYLE == "02_cel_anime":
        d, s2r, ramp, mix, e = (N("ShaderNodeBsdfDiffuse"), N("ShaderNodeShaderToRGB"), N("ShaderNodeValToRGB"),
                                N("ShaderNodeMix"), N("ShaderNodeEmission"))
        d.inputs["Color"].default_value = (1, 1, 1, 1)
        L(d.outputs[0], s2r.inputs[0])
        cr = ramp.color_ramp
        cr.interpolation = "CONSTANT"
        cr.elements[0].position, cr.elements[0].color = 0.0, (0.52, 0.46, 0.66, 1)
        cr.elements[1].position, cr.elements[1].color = 0.42, (1.08, 1.06, 1.02, 1)
        L(s2r.outputs[0], ramp.inputs[0])
        mix.data_type, mix.blend_type = "RGBA", "MULTIPLY"
        mix.inputs["Factor"].default_value = 1.0
        L(csock, mix.inputs["A"])
        L(ramp.outputs[0], mix.inputs["B"])
        L(mix.outputs["Result"], e.inputs["Color"])
        L(e.outputs[0], out.inputs["Surface"])
    else:
        p = N("ShaderNodeBsdfPrincipled")
        L(csock, p.inputs["Base Color"])
        r = {"01_soft_clay": 0.72, "06_feature_3d": 0.55, "08_polygon_pop": 0.6, "10_brick_town": 0.16}[STYLE]
        if kind == "metal":
            r = 0.3
            p.inputs["Metallic"].default_value = 0.8
        p.inputs["Roughness"].default_value = rough if rough is not None else r
        if STYLE == "01_soft_clay":
            p.inputs["Subsurface Weight"].default_value = 0.12
            p.inputs["Subsurface Scale"].default_value = 0.012
            co, nz, bump, wave = (N("ShaderNodeTexCoord"), N("ShaderNodeTexNoise"), N("ShaderNodeBump"),
                                  N("ShaderNodeTexWave"))
            wave.wave_type = "RINGS"
            wave.inputs["Scale"].default_value = 38
            wave.inputs["Distortion"].default_value = 9
            nz.inputs["Scale"].default_value = 22
            L(co.outputs["Object"], nz.inputs["Vector"])
            L(co.outputs["Object"], wave.inputs["Vector"])
            add = N("ShaderNodeMath")
            add.operation = "MULTIPLY_ADD"
            add.inputs[1].default_value = 0.09
            L(wave.outputs["Fac"], add.inputs[0])
            L(nz.outputs["Fac"], add.inputs[2])
            bump.inputs["Strength"].default_value = 0.3
            bump.inputs["Distance"].default_value = 0.012
            L(add.outputs[0], bump.inputs["Height"])
            L(bump.outputs[0], p.inputs["Normal"])
        L(p.outputs[0], out.inputs["Surface"])
    MATS[key] = m
    return m


def outline_mat():
    if "outline" not in bpy.data.materials:
        m = bpy.data.materials.new("outline")
        m.use_nodes = True
        nt = m.node_tree
        nt.nodes.clear()
        e, o = nt.nodes.new("ShaderNodeEmission"), nt.nodes.new("ShaderNodeOutputMaterial")
        e.inputs["Color"].default_value = (0.012, 0.008, 0.02, 1)
        nt.links.new(e.outputs[0], o.inputs["Surface"])
        m.use_backface_culling = True
    return bpy.data.materials["outline"]


def add_outline(o, thick=0.0045):
    if STYLE != "02_cel_anime":
        return
    o.data.materials.append(outline_mat())
    s = o.modifiers.new("hull", "SOLIDIFY")
    s.thickness, s.offset, s.use_flip_normals, s.use_rim = thick, 1.0, True, False
    s.material_offset = len(o.data.materials) - 1


# ---------------------------------------------------------------- primitives (props and set only)
def link(o):
    bpy.context.scene.collection.objects.link(o)
    return o


def mesh_obj(name, bm, mat_, smooth=False):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat_)
    if smooth:
        for p in me.polygons:
            p.use_smooth = True
    return link(bpy.data.objects.new(name, me))


def box(size, loc, mat_, bevel=0.006, rot=None, outline=True):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    o = mesh_obj("box", bm, mat_)
    o.location = loc
    if rot:
        o.rotation_euler = rot
    if bevel and min(size) > bevel * 2.5:
        b = o.modifiers.new("b", "BEVEL")
        b.width = bevel if STYLE != "01_soft_clay" else min(bevel * 2.6, min(size) * 0.35)
        b.segments = 1 if STYLE == "08_polygon_pop" else 3
    if outline:
        add_outline(o, 0.004)
    return o


def cyl(r, h, loc, mat_, seg=20, rot=None, r2=None):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=8 if STYLE == "08_polygon_pop" else seg,
                          radius1=r, radius2=r if r2 is None else r2, depth=h)
    o = mesh_obj("cyl", bm, mat_, smooth=STYLE not in ("08_polygon_pop",))
    if STYLE != "08_polygon_pop":
        o.data.set_sharp_from_angle(angle=math.radians(40))
    o.location = loc
    if rot:
        o.rotation_euler = rot
    add_outline(o, 0.0035)
    return o


def blob(scale, loc, mat_, sub=3):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
    bmesh.ops.scale(bm, vec=scale, verts=bm.verts)
    o = mesh_obj("blob", bm, mat_, smooth=True)
    o.location = loc
    return o


def tube(points, r, mat_, cyclic=False):
    cu = bpy.data.curves.new("tube", "CURVE")
    cu.dimensions, cu.bevel_depth, cu.bevel_resolution, cu.use_fill_caps = "3D", r, 2, True
    sp = cu.splines.new("POLY")
    sp.points.add(len(points) - 1)
    for p, co in zip(sp.points, points):
        p.co = (*co, 1)
    sp.use_cyclic_u = cyclic
    cu.materials.append(mat_)
    return link(bpy.data.objects.new("tube", cu))


def attach(o, arm, bone):
    """Bone-parent o, keeping its rest-pose world transform (call while the rig is in rest pose at origin)."""
    bpy.context.view_layer.update()
    mw = o.matrix_world.copy()
    o.parent, o.parent_type, o.parent_bone = arm, "BONE", bone
    bpy.context.view_layer.update()
    o.matrix_world = mw


# ---------------------------------------------------------------- characters
def region_of(group):
    if group.startswith(("Head", "Neck")):
        return "head"
    for key, r in (("Forearm", "forearm"), ("Upperarm", "upperarm"), ("Hand", "hand"), ("Thigh", "thigh"),
                   ("Calf", "calf"), ("Foot", "foot"), ("Toe", "foot"), ("Spine", "torso"), ("Clavicle", "torso")):
        if key in group:
            return r
    return "hips"


def classify(who, reg, c, p, ez):
    """Colour class of one face from bone region, sampled texture colour c (sRGB) and rest position p."""
    h, s, v = colorsys.rgb_to_hsv(*c)
    skin = (h < 0.11 or h > 0.97) and 0.22 < s < 0.86 and 0.22 < v < 0.97
    front = p.x > 0.015
    if reg == "hand":
        return "skin"
    if reg == "foot":
        return "shoes"
    if reg == "head" and who == "me" and p.z < 0.792:
        return "polo"                              # tie knot weighted to the neck
    if reg == "head":
        hairline = (p.z > ez + 0.033) or (p.x < -0.012 and p.z > ez - 0.035)
        if who == "owen":
            if hairline:
                return "hair"
            if front and p.z < ez - 0.022 and p.z > ez - 0.075 and (s < 0.3 or v < 0.35):
                return "skin"                      # remove the moustache
            if s < 0.25 and p.x < 0.02 and p.z > ez - 0.03:
                return "hair"
        if who == "alex":
            if (h < 0.035 or h > 0.96) and s > 0.65 and p.z > ez + 0.002:
                return "hair"                      # the red cap becomes hair
            if hairline:
                return "hair"
        if who == "me" and (hairline and (v < 0.5 or p.x < -0.012)):
            return "hair"
        if who == "maya":
            if v < 0.16 and (hairline or p.x < 0.02 or abs(p.y) > 0.045):
                return "hair"
            if h > 0.08 and h < 0.17 and s > 0.4 and abs(p.y) > 0.045:
                return "hair"                      # hoop earrings
        if who in ("me", "alex") and front and p.z < ez - 0.036 and p.z > ez - 0.088 and skin:
            mouth = abs(p.z - (ez - 0.052)) < 0.008 and abs(p.y) < 0.02
            return "skin" if mouth else "stubble"
        if who == "owen" and p.z > ez + 0.01:
            return "skin"                          # painted brows; new ones are added as geometry
        return "skin" if skin else "keep"
    if who == "maya" and reg in ("torso", "hips") and p.z < 0.64:
        return "blazer" if p.z > 0.505 else "pants"
    if who == "me":
        if reg == "torso":
            return "skin" if skin and p.z > 0.795 and v > 0.4 else "polo"
        if reg == "upperarm":
            return "polo"
        if reg == "forearm":
            return "skin"
        return "polo" if p.z > 0.53 else "pants"
    if who == "alex":
        if reg in ("torso", "hips"):
            if p.z > 0.775 and skin:
                return "skin"
            if front and abs(p.y) < 0.017 + max(0, p.z - 0.62) * 0.16 and p.z > 0.5:
                return "tee"
            return "hoodie" if p.z > 0.47 else "pants"
        if reg in ("upperarm", "forearm"):
            return "hoodie"
        return "hoodie" if reg == "thigh" and p.z > 0.47 else "pants"
    if who == "maya":
        if reg in ("torso", "hips", "upperarm", "forearm"):
            if skin and s > 0.4:
                return "skin"
            if v < 0.13 and reg in ("torso", "upperarm") and p.z > 0.66 and (p.x < -0.01 or abs(p.y) > 0.05):
                return "hair"
            if v > 0.55:
                return "top"
            return "blazer" if p.z > 0.47 else "pants"
        return "pants"
    if reg == "torso":
        return "skin" if skin and p.z > 0.76 else "shirt"
    if reg == "upperarm":
        return "shirt"
    if reg == "forearm":
        return "shirt" if abs(p.y) < 0.292 else "skin"
    if reg == "hips" and p.z > 0.545:
        return "shirt"
    return "belt" if reg == "hips" and p.z > 0.525 else "chinos"


def build_char(who):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(M, "assets", RIG[who]))
    new = set(bpy.data.objects) - before
    arm = next(o for o in new if o.type == "ARMATURE")
    body = next(o for o in new if o.type == "MESH" and o.find_armature() and len(o.data.vertices) > 500)
    for o in list(new):
        if o not in (arm, body):
            bpy.data.objects.remove(o)
    bpy.context.view_layer.update()
    me = body.data
    src = me.materials[0].node_tree
    img = next(n.image for n in src.nodes if n.type == "TEX_IMAGE" and n.image.name.startswith("Color"))
    W, H = img.size
    px = list(img.pixels)
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0004)   # weld UV-seam splits (holes when smoothed)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=1, use_grid_fill=True)
    bm.to_mesh(me)
    bm.free()
    mw = body.matrix_world.copy()
    inv = mw.inverted()
    names = [g.name for g in body.vertex_groups]
    regions = {}

    def dom(vids):
        tot = {}
        for i in vids:
            for g in me.vertices[i].groups:
                tot[names[g.group]] = tot.get(names[g.group], 0) + g.weight
        return max(tot, key=tot.get) if tot else "Hip"

    uv = me.uv_layers.active.data
    ez = EYES[who][2]
    labels, faces_rgb = [], []
    for poly in me.polygons:
        g = dom(poly.vertices)
        reg = region_of(g)
        samples = []
        cu = sum((uv[i].uv for i in poly.loop_indices), Vector((0, 0))) / len(poly.loop_indices)
        for t in (cu, cu.lerp(uv[poly.loop_start].uv, 0.5), cu.lerp(uv[poly.loop_start + 1].uv, 0.5)):
            i = (int((t.y % 1) * (H - 1)) * W + int((t.x % 1) * (W - 1))) * 4
            samples.append(px[i:i + 3])
        c = [sorted(s[k] for s in samples)[1] for k in range(3)]
        p = mw @ poly.center
        labels.append(classify(who, reg, c, p, ez))
        faces_rgb.append(c)
        regions[poly.index] = (reg, g)
    # majority filter over neighbouring faces: removes the speckled region edges
    by_edge = {}
    for poly in me.polygons:
        for k in poly.edge_keys:
            by_edge.setdefault(k, []).append(poly.index)
    for _ in range(3):
        nxt = list(labels)
        for poly in me.polygons:
            around = [labels[j] for k in poly.edge_keys for j in by_edge[k] if j != poly.index]
            for lab in set(around):
                if lab != "keep" and labels[poly.index] != "keep" and around.count(lab) >= 2:
                    nxt[poly.index] = lab
        labels = nxt
    if who in ("me", "alex"):   # one clean beard patch instead of face-by-face texture noise
        for poly in me.polygons:
            p = mw @ poly.center
            if regions[poly.index][0] == "head" and p.x > 0.012 and ez - 0.092 < p.z < ez - 0.037 \
                    and labels[poly.index] in ("keep", "skin", "stubble"):
                mouth = abs(p.z - (ez - 0.052)) < 0.009 and abs(p.y) < 0.02
                labels[poly.index] = "skin" if mouth else "stubble"
    # slot materials
    col = dict(COL[who])
    col.setdefault("shoes", lin("#17161a"))
    col.setdefault("belt", lin("#4a2e1c"))
    col.setdefault("skin", lin("#c8906c"))
    col["stubble"] = tuple(a * 0.3 + b * 0.7 for a, b in zip(col["hair"], col["skin"])) if who == "me" else \
        tuple(a * 0.18 + b * 0.82 for a, b in zip(col["hair"], col["skin"]))
    orig = material(who + "_tex", (1, 1, 1), tex=img)
    me.materials.clear()
    slots = {}
    for poly, lab in zip(me.polygons, labels):
        if lab not in slots:
            slots[lab] = len(me.materials)
            me.materials.append(orig if lab == "keep" else material(f"{who}_{lab}", col[lab]))
        poly.material_index = slots[lab]
    # reshape in rest pose: hair volume, cap brim, slimmer manager
    normals = [v.normal.copy() for v in me.vertices]
    kinds = [set() for _ in me.vertices]
    for poly, lab in zip(me.polygons, labels):
        for i in poly.vertices:
            kinds[i].add(lab)
    seed = {"me": 3.0, "alex": 11.0, "maya": 0.0, "owen": 5.0}[who]
    for i, v in enumerate(me.vertices):
        p = mw @ v.co
        if "hair" in kinds[i] and p.z > ez - 0.02 and who != "maya":
            edge = 0.45 if len(kinds[i]) > 1 else 1.0
            if who == "alex" and p.x < -0.052 and p.z > ez - 0.01:
                p.x = -0.052 + (p.x + 0.052) * 0.15          # fold the cap brim into the head
            up = max(0.0, p.z - ez - 0.02)
            amt = {"me": 0.008, "alex": 0.011, "owen": 0.007}[who] * edge
            jitter = noise.noise(p * 55 + Vector((seed, 0, 0)))
            n = (mw.to_3x3() @ normals[i]).normalized()
            p += n * amt * (1 + jitter * (1.3 if who == "alex" else 0.6))
            if who == "owen":
                p.z += min(0.018, up * 0.35) * edge * (1.35 if p.y > -0.018 else 0.55)
        if who == "owen" and p.z > 0.79:
            p.y *= 0.92 if p.z > ez - 0.01 else 0.84
        if who == "owen" and 0.36 < p.z < 0.80 and abs(p.y) < 0.17:
            k = math.exp(-((p.z - 0.58) / 0.13) ** 2)
            p.x = 0.004 + (p.x - 0.004) * (1 - 0.36 * k)
            if p.z < 0.74:
                p.y *= 1 - 0.20 * k
        v.co = inv @ p
    me.update()
    ch = {"who": who, "arm": arm, "body": body, "col": col, "eyes": [], "regions": regions, "labels": labels,
          "rgb": faces_rgb}
    face_features(ch)
    accessories(ch)
    style_body(ch)
    return ch


def surface_x(bvh, y, z):
    hit = bvh.ray_cast(Vector((1.0, y, z)), Vector((-1, 0, 0)))
    return hit[0].x if hit[0] else 0.06


def face_features(ch):
    who, arm, body = ch["who"], ch["arm"], ch["body"]
    mw = body.matrix_world
    ch["bvh"] = bvh = BVHTree.FromPolygons([mw @ v.co for v in body.data.vertices],
                                           [tuple(p.vertices) for p in body.data.polygons])
    yl, yr, ez = EYES[who]
    white = material("eyewhite", lin("#f4f1ea"), rough=0.35)
    dark = material("pupil", lin("#1a100c"), rough=0.3)
    ch["white"], ch["dark"] = white, dark
    brick = STYLE == "10_brick_town"
    for y in (yl, yr):
        x = surface_x(bvh, y, ez)
        w = blob((0.0035, 0.0092, 0.0062), (x + 0.0006, y, ez), white, 2)
        p = blob((0.0028, 0.0042, 0.0046), (x + 0.004, y, ez), dark, 2)
        for o in (w, p):
            attach(o, arm, "Head")
        ch["eyes"].append((w, p, w.matrix_basis.copy(), p.matrix_basis.copy()))
    # expression pieces, shown per frame
    mid = (yl + yr) / 2
    mz = ez - 0.052
    mx = surface_x(bvh, mid, mz) + 0.002
    smile = tube([(mx - 0.004 * (abs(k) / 4), mid + k * 0.0058, mz + 0.0105 * (k / 4) ** 2) for k in range(-4, 5)],
                 0.0026, material("lip", lin("#6a2a22")))
    ring = [(mx, mid + 0.014 * math.cos(a), mz - 0.004 + 0.009 * math.sin(a)) for a in
            [i * math.tau / 14 for i in range(14)]]
    gape = blob((0.004, 0.0135, 0.0095), (mx - 0.001, mid, mz - 0.004), material("mouthin", lin("#2a0c0c")), 2)
    lips = tube(ring, 0.0022, material("lip", lin("#8a4436")), cyclic=True)
    brows = []
    for y, sgn in ((yl, -1), (yr, 1)):
        bx = surface_x(bvh, y, ez + 0.027) + 0.003
        brows.append(tube([(bx, y - 0.012, ez + 0.027 - (0.005 if sgn > 0 else 0)),
                           (bx + 0.001, y, ez + 0.031),
                           (bx, y + 0.012, ez + 0.027 - (0.005 if sgn < 0 else 0))], 0.0028,
                          material(who + "_brow", COL[who]["hair"])))
    if STYLE == "08_polygon_pop":
        for o in (smile, gape, lips):
            o.location.x += 0.005
    for o in [smile, gape, lips] + brows:
        attach(o, arm, "Head")
    ch["smile"], ch["open"], ch["brows"] = [smile], [gape, lips], brows


def accessories(ch):
    who, arm, bvh = ch["who"], ch["arm"], ch["bvh"]
    yl, yr, ez = EYES[who]
    if who == "maya" or (who == "me" and STYLE == "10_brick_town"):
        frame = material(who + "_glasses", COL[who]["glasses"], rough=0.25)
        tort = material("tort2", lin("#b07a30"), rough=0.25)
        x = max(surface_x(bvh, yl, ez), surface_x(bvh, yr, ez)) + (0.009 if STYLE != "10_brick_town" else 0.02)
        for y in (yl - 0.002, yr + 0.002):
            pts = [(x, y + 0.0165 * math.copysign(abs(math.cos(a)) ** 0.7, math.cos(a)),
                    ez + 0.012 * math.copysign(abs(math.sin(a)) ** 0.7, math.sin(a)))
                   for a in [i * math.tau / 18 for i in range(18)]]
            attach(tube(pts, 0.0027, frame, cyclic=True), arm, "Head")
            if who == "maya":
                attach(blob((0.003, 0.004, 0.004), (x + 0.001, y + 0.014, ez + 0.007), tort, 1), arm, "Head")
        attach(tube([(x, yl + 0.0125, ez + 0.003), (x, yr - 0.0125, ez + 0.003)], 0.002, frame), arm, "Head")
    if who in ("alex", "me") and who == "alex":
        blue = material("lanyard", COL["alex"]["lanyard"], rough=0.5)
        for side in (-1, 1):
            pts = []
            for i in range(9):
                t = i / 8
                y, z = side * (0.036 * (1 - t) + 0.004), 0.792 - 0.175 * t
                pts.append((surface_x(bvh, y, z) + 0.006, y, z))
            attach(tube(pts, 0.0042, blue), arm, "Spine02")
        x = surface_x(bvh, 0.0, 0.59) + 0.012
        attach(box((0.005, 0.042, 0.056), (x, 0, 0.592), material("badge", lin("#eef2f7")), 0.002), arm, "Spine02")
        attach(box((0.005, 0.022, 0.022), (x + 0.002, 0, 0.598), material("badgepic", lin("#c08a68")), 0), arm,
               "Spine02")
    if who in ("alex", "me"):   # locks of hair so it does not read as a cap
        body, me_ = ch["body"], ch["body"].data
        hair = [p for p, lab in zip(me_.polygons, ch["labels"]) if lab == "hair" and (body.matrix_world @ p.center).z > ez + 0.02]
        rnd = random.Random(21)
        hm = material(who + "_hair", COL[who]["hair"])
        for poly in rnd.sample(hair, min(len(hair), 46 if who == "alex" else 16)):
            c = body.matrix_world @ poly.center
            n = (body.matrix_world.to_3x3() @ poly.normal).normalized()
            side = Vector((rnd.uniform(0.2, 1), rnd.uniform(-1, 1), rnd.uniform(-0.7, 0.2))).normalized()
            d = (side - n * side.dot(n)).normalized()
            length = rnd.uniform(0.014, 0.028) * (1.0 if who == "alex" else 0.65)
            attach(tube([c + n * 0.001 - d * length * 0.5, c + n * 0.008, c + n * 0.004 + d * length], 0.0036, hm),
                   arm, "Head")
    if who == "me":
        x = surface_x(bvh, 0.0, 0.745)
        for i, z in enumerate((0.755, 0.73, 0.705)):       # polo placket buttons and collar
            attach(blob((0.003, 0.0038, 0.0038), (surface_x(bvh, 0.004, z) + 0.003, 0.004, z),
                        material("button", lin("#d8dbe4")), 1), arm, "Spine02")
        collar = material("collar", lin("#2c3b63"))
        for side in (-1, 1):
            attach(tube([(surface_x(bvh, side * 0.034, 0.79) + 0.004, side * 0.034, 0.79),
                         (x + 0.012, side * 0.006, 0.752),
                         (surface_x(bvh, side * 0.044, 0.762) + 0.005, side * 0.044, 0.762)], 0.0055, collar), arm,
                   "Spine02")


# ---------------------------------------------------------------- per-style body treatment
def style_body(ch):
    body, arm = ch["body"], ch["arm"]
    if STYLE == "01_soft_clay":
        for p in body.data.polygons:
            p.use_smooth = True
        s = body.modifiers.new("sub", "SUBSURF")
        s.levels = s.render_levels = 1
        sm = body.modifiers.new("soften", "SMOOTH")
        sm.factor, sm.iterations = 0.55, 4
    elif STYLE == "08_polygon_pop":
        d = body.modifiers.new("dec", "DECIMATE")
        d.ratio = 0.11
        d.delimit = {"MATERIAL"}
        body.modifiers.move(len(body.modifiers) - 1, 0)
        for p in body.data.polygons:
            p.use_smooth = False
    elif STYLE == "02_cel_anime":
        for p in body.data.polygons:
            p.use_smooth = True
        ez = EYES[ch["who"]][2]
        vg = body.vertex_groups.new(name="hull")
        for v in body.data.vertices:
            p = body.matrix_world @ v.co
            nose = p.x > 0.02 and abs(p.y) < 0.045 and ez - 0.075 < p.z < ez + 0.01
            vg.add([v.index], 0.0 if nose else 1.0, "REPLACE")
        add_outline(body, 0.0048)
        body.modifiers["hull"].vertex_group = "hull"
    elif STYLE == "10_brick_town":
        voxelize(ch)
    else:
        for p in body.data.polygons:
            p.use_smooth = True


def voxelize(ch):
    """Brick figure built from the rigged mesh: surface voxels, each rigidly weighted to its face's bone."""
    who, arm, body = ch["who"], ch["arm"], ch["body"]
    me, mw = body.data, body.matrix_world
    S = 0.0155
    cells = {}
    head_mats = {"keep"}
    BIG = 1.28
    neck = arm.matrix_world @ arm.data.bones["Head"].head_local
    names = [g.name for g in body.vertex_groups]
    weights = {}
    me.calc_loop_triangles()
    for tri in me.loop_triangles:
        a, b, c = (mw @ me.vertices[i].co for i in tri.vertices)
        reg, grp = ch["regions"][tri.polygon_index]
        lab = ch["labels"][tri.polygon_index]
        if lab in head_mats or lab == "stubble":
            lab = "skin" if lab in head_mats else lab
        if reg == "head":
            a, b, c = (neck + (q - neck) * BIG for q in (a, b, c))
        n = int(max((b - a).length, (c - a).length, (c - b).length) / (S * 0.45)) + 1
        for i in range(n + 1):
            for j in range(n + 1 - i):
                p = a + (b - a) * (i / n) + (c - a) * (j / n)
                k = (round(p.x / S), round(p.y / S), round(p.z / S))
                cells.setdefault(k, {}).setdefault((lab, grp), 0)
                cells[k][(lab, grp)] += 1
                if k not in weights:   # skin weights of the nearest corner, so knees and elbows stay closed
                    corner = max((1 - i / n - j / n, 0), (i / n, 1), (j / n, 2))[1]
                    weights[k] = [(names[g.group], g.weight)
                                  for g in me.vertices[tri.vertices[corner]].groups if g.weight > 0.02]
    def template(make):
        t = bmesh.new()
        make(t)
        t.verts.index_update()
        out = [v.co.copy() for v in t.verts], [[v.index for v in f.verts] for f in t.faces]
        t.free()
        return out

    def brick(t):
        bmesh.ops.create_cube(t, size=S * 0.97)
        bmesh.ops.bevel(t, geom=t.edges[:], offset=0.0014, segments=1, affect="EDGES", profile=0.5)

    cube = template(brick)
    stud = template(lambda t: bmesh.ops.create_cone(t, cap_ends=True, segments=10, radius1=S * 0.27,
                                                    radius2=S * 0.27, depth=S * 0.3))
    verts, faces, mats, labs, vg = [], [], [], [], {}
    for k, votes in cells.items():
        lab, grp = max(votes, key=votes.get)
        c = Vector(k) * S
        if lab not in labs:
            labs.append(lab)
        parts = [(cube, c)]
        if (k[0], k[1], k[2] + 1) not in cells and (k[0] + k[1]) % 2 == 0:
            parts.append((stud, c + Vector((0, 0, S * 0.63))))
        for (tv, tf), at in parts:
            n = len(verts)
            verts += [v + at for v in tv]
            faces += [[i + n for i in f] for f in tf]
            mats += [labs.index(lab)] * len(tf)
            for name, w in weights[k] or [(grp, 1.0)]:
                vg.setdefault((name, round(w, 2)), []).extend(range(n, len(verts)))
    new = bpy.data.meshes.new(who + "_brick")
    new.from_pydata(verts, [], faces)
    col = ch["col"]
    for lab in labs:
        new.materials.append(material(f"{who}_{lab}", col.get(lab, col["skin"])))
    new.polygons.foreach_set("material_index", mats)   # after the slots exist
    o = link(bpy.data.objects.new(who + "_brick", new))
    for (name, w), ids in vg.items():
        (o.vertex_groups.get(name) or o.vertex_groups.new(name=name)).add(ids, w, "REPLACE")
    mod = o.modifiers.new("arm", "ARMATURE")
    mod.object = arm
    o.parent = arm
    body.hide_render = body.hide_viewport = True
    ch["body"] = o
    # move the face pieces out onto the enlarged brick head
    bpy.context.view_layer.update()
    grow = Matrix.Translation(neck) @ Matrix.Scale(BIG, 4) @ Matrix.Translation(-neck)
    for f in [c for c in arm.children if c.parent_type == "BONE" and c.parent_bone == "Head"]:
        f.matrix_world = Matrix.Translation((0.017, 0, 0)) @ grow @ f.matrix_world
        bpy.context.view_layer.update()
    ch["eyes"] = [(w, p, w.matrix_basis.copy(), p.matrix_basis.copy()) for w, p, _, _ in ch["eyes"]]


# ---------------------------------------------------------------- posing
def aim(arm, bone, child, direction):
    pb = arm.pose.bones[bone]
    end = arm.pose.bones[child].head if child else pb.tail
    d = (end - pb.head).rotation_difference(Vector(direction).normalized()).to_matrix().to_4x4()
    T = Matrix.Translation(pb.head)
    pb.matrix = T @ d @ T.inverted() @ pb.matrix
    bpy.context.view_layer.update()


def turn(arm, bone, axis, deg):
    pb = arm.pose.bones[bone]
    T = Matrix.Translation(pb.head)
    pb.matrix = T @ Matrix.Rotation(math.radians(deg), 4, axis) @ T.inverted() @ pb.matrix
    bpy.context.view_layer.update()


def place(ch, at=(0, 0), heading=0.0, sit=False, lean=0.0, head=(0.0, 0.0), L=None, R=None, z=0.0, look=(0.0, 0.0),
          wide=1.0, brow=False, smile=False, gape=False, lids=False):
    """Arm specs are (upperarm, forearm, hand) directions in character space: x forward, y the character's left."""
    arm = ch["arm"]
    arm.location, arm.rotation_euler, arm.rotation_mode = (0, 0, 0), (0, 0, 0), "XYZ"
    for pb in arm.pose.bones:
        pb.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()
    if sit:
        for s, sg in (("L", 1), ("R", -1)):
            aim(arm, f"{s}_Thigh", f"{s}_Calf", (1, 0.16 * sg, 0.02))
            aim(arm, f"{s}_Calf", f"{s}_Foot", (0.08, 0, -1))
    if lean:
        turn(arm, "Spine01", "Y", lean)
    for s, sg, spec in (("L", 1, L), ("R", -1, R)):
        u, f, h = spec or ((0.02, 0.2 * sg, -1), (0.12, 0.05 * sg, -1), (0.15, 0, -1))
        aim(arm, f"{s}_Upperarm", f"{s}_Forearm", u)
        aim(arm, f"{s}_Forearm", f"{s}_Hand", f)
        aim(arm, f"{s}_Hand", None, h)
    yaw, pitch = head
    if yaw:
        turn(arm, "Head", "Z", yaw)
    if pitch:
        turn(arm, "Head", "Y", pitch - lean * 0.6)
    elif lean:
        turn(arm, "Head", "Y", -lean * 0.6)
    arm.location = (at[0], at[1], (-0.2 if sit else 0.0) + z)
    arm.rotation_euler = (0, 0, math.radians(-90 + heading))
    ly, lz = look
    for w, p, wb, pb0 in ch["eyes"]:
        w.matrix_basis, p.matrix_basis = wb.copy(), pb0.copy()
        w.scale = (w.scale.x, w.scale.y * wide, w.scale.z * wide * (0.65 if lids else 1))
        if wide > 1.2 and STYLE != "10_brick_town":
            p.scale = (p.scale.x, p.scale.y * 0.72, p.scale.z * 0.72)
            fwd = p.parent.data.bones["Head"].matrix_local.to_3x3().inverted() @ Vector((0.0028, 0, 0))
            w.location, p.location = w.location + fwd, p.location + fwd
        move = Vector((0, ly * 0.0042, lz * 0.003))
        p.location = p.location + p.parent.data.bones["Head"].matrix_local.to_3x3().inverted() @ move
    for o in ch["smile"]:
        o.hide_render = not smile
    for o in ch["open"]:
        o.hide_render = not gape
    for o in ch["brows"]:
        o.hide_render = not (brow or STYLE == "10_brick_town")
    for o in bpy.context.scene.collection.objects:
        if o.parent == arm:
            o.hide_viewport = False
    bpy.context.view_layer.update()


def hidden(ch, flag):
    for o in [ch["arm"]] + list(ch["arm"].children_recursive):
        if o == ch["body"] or o.type != "MESH" or not o.name.startswith("tripo"):
            o.hide_render = flag or (o.hide_render and o.name.startswith("tube"))
    if STYLE == "10_brick_town":
        for o in ch["arm"].children_recursive:
            if o.name.startswith("tripo"):
                o.hide_render = True


def bone_world(ch, bone, tail=False):
    pb = ch["arm"].pose.bones[bone]
    return ch["arm"].matrix_world @ (pb.tail if tail else pb.head)


# ---------------------------------------------------------------- office set and props
def pbr(folder, tint, tile):
    img = bpy.data.images.load(os.path.join(PBR, folder, "Diffuse.jpg"), check_existing=True)
    m = material("pbr_" + folder, tint, tex=img, tile=tile, rough=0.5)
    nt = m.node_tree
    p = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    t = next(n for n in nt.nodes if n.type == "TEX_IMAGE")
    mp = next(n for n in nt.nodes if n.type == "MAPPING")
    for file, sock in (("Rough.jpg", "Roughness"), ("nor_gl.jpg", "Normal")):
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(os.path.join(PBR, folder, file), check_existing=True)
        n.image.colorspace_settings.name = "Non-Color"
        n.projection, n.projection_blend = "BOX", t.projection_blend
        nt.links.new(mp.outputs[0], n.inputs["Vector"])
        if sock == "Normal":
            nm = nt.nodes.new("ShaderNodeNormalMap")
            nm.inputs["Strength"].default_value = 0.5
            nt.links.new(n.outputs["Color"], nm.inputs["Color"])
            nt.links.new(nm.outputs[0], p.inputs["Normal"])
        else:
            nt.links.new(n.outputs["Color"], p.inputs[sock])
    return m


PALETTE = {
    "01_soft_clay": dict(wall="#d8c9b4", floor="#b99572", desk="#e6d3b8", frame="#6c7a86", accent="#d9785a",
                         plant="#7fa36b", sky="#bcd6e6", chair="#5f7380"),
    "02_cel_anime": dict(wall="#bfe0f0", floor="#7f8fc4", desk="#f7d9a8", frame="#39406b", accent="#ff7a59",
                         plant="#46b96a", sky="#8fd3ff", chair="#4b57a0"),
    "06_feature_3d": dict(wall="#b8b4ac", floor="#8a6b50", desk="#a8835f", frame="#3a3d42", accent="#8a4b32",
                          plant="#3f5e36", sky="#c7dcef", chair="#25282e"),
    "08_polygon_pop": dict(wall="#4c3a8c", floor="#2a2150", desk="#ffb443", frame="#1c1638", accent="#ff4f8b",
                           plant="#25d3a2", sky="#3fd8ff", chair="#ef3e6d"),
    "10_brick_town": dict(wall="#d9d9d2", floor="#3f8f4e", desk="#e3b73c", frame="#2b2d33", accent="#d2342a",
                          plant="#2e8b3d", sky="#5aa9e6", chair="#1f6fc4"),
}


def C(name):
    return lin(PALETTE[STYLE][name])


def screen_image():
    if "screen" in bpy.data.images:
        return bpy.data.images["screen"]
    W, H = 160, 100
    img = bpy.data.images.new("screen", W, H, alpha=True)
    px = [0.93, 0.95, 0.96, 1.0] * (W * H)

    def dot(x, y, c):
        if 0 <= x < W and 0 <= y < H:
            px[(y * W + x) * 4:(y * W + x) * 4 + 3] = c

    for x in range(W):
        for y in range(H - 11, H):
            dot(x, y, (0.10, 0.45, 0.22))
    for row in range(6):
        cy = H - 20 - row * 13
        for dx in range(-5, 6):
            for dy in range(-5, 6):
                if dx * dx + dy * dy <= 27:
                    dot(14 + dx, cy + dy, (0.08, 0.66, 0.24))
        for k in range(3):
            for t in range(2):
                dot(11 + k, cy - k + t, (1, 1, 1))
        for k in range(5):
            for t in range(2):
                dot(13 + k, cy - 2 + k + t, (1, 1, 1))
        for x in range(26, 26 + 70 + (row * 37) % 50):
            for y in range(cy - 2, cy + 2):
                dot(x, y, (0.45, 0.50, 0.55))
        for x in range(135, 150):
            for y in range(cy - 3, cy + 3):
                dot(x, y, (0.12, 0.70, 0.30))
    img.pixels = px
    img.pack()
    return img


def quad(w, h, loc, mat_, rot):
    bm = bmesh.new()
    uvl = bm.loops.layers.uv.new()
    vs = [bm.verts.new((x * w / 2, 0, z * h / 2)) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    f = bm.faces.new(vs)
    for loop, t in zip(f.loops, ((0, 0), (1, 0), (1, 1), (0, 1))):
        loop[uvl].uv = t
    o = mesh_obj("quad", bm, mat_)
    o.location, o.rotation_euler = loc, rot
    return o


def monitor(x, y, yaw, screen=True, z=0.42, w=0.3):
    frame = material("monframe", C("frame"), kind="metal" if STYLE == "06_feature_3d" else "matte")
    R = Matrix.Rotation(math.radians(yaw), 4, "Z")
    cz = z + 0.06 + w * 0.32
    parts = [box((w, 0.018, w * 0.64), (x, y, cz), frame, rot=(0, 0, math.radians(yaw))),
             box((0.025, 0.02, 0.09), Vector((x, y, z + 0.05)) + R @ V(0, 0.015, 0), frame),
             box((0.11, 0.07, 0.012), (x, y, z + 0.006), frame)]
    if screen:
        parts.append(quad(w - 0.018, w * 0.64 - 0.018, Vector((x, y, cz)) + R @ V(0, -0.0105, 0),
                          material("screenmat", (1, 1, 1), tex=screen_image(), emit=1.0),
                          (0, 0, math.radians(yaw))))
    return parts


def laptop(x, y, lid_deg, z=0.42):
    """Hinge on the camera side; the lid back faces the camera when open."""
    body = material("lapbody", lin("#8d929b"), kind="metal" if STYLE != "10_brick_town" else "matte")
    keys = material("lapkeys", lin("#1d1f24"))
    parts = [box((0.25, 0.16, 0.014), (x, y, z + 0.007), body),
             box((0.21, 0.09, 0.003), (x, y + 0.02, z + 0.015), keys, 0)]
    a = math.radians(lid_deg)
    hinge = Vector((x, y - 0.08, z + 0.016))
    d = Vector((0, math.cos(a), math.sin(a)))           # from hinge along the lid; 0 deg = closed over keys
    centre = hinge + d * 0.08
    parts.append(box((0.25, 0.16, 0.01), centre, body, 0.004, rot=(a, 0, 0)))
    out = Vector((0, -math.sin(a), math.cos(a)))
    parts.append(box((0.032, 0.032, 0.003), centre + out * 0.0065, material("laplogo", lin("#e8ecf2"), emit=0.6), 0,
                     rot=(a, 0, 0), outline=False))
    return parts


def mug(pos):
    m = material("mug", COL["alex"]["mug"], rough=0.25)
    parts = [cyl(0.034, 0.078, pos, m, 24)]
    parts.append(cyl(0.027, 0.006, pos + V(0, 0, 0.0385), material("coffee", lin("#3a2010"), rough=0.2), 24))
    handle = [pos + V(0.032 + 0.022 * math.sin(a), 0, 0.022 * math.cos(a)) for a in
              [i * math.pi / 10 for i in range(11)]]
    parts.append(tube(handle, 0.0075, m))
    return parts


def build_set():
    feat = STYLE == "06_feature_3d"
    floor = pbr("floor_wood", (1, 1, 1), 1.6) if feat else material("floor", C("floor"))
    wall = pbr("wall_plaster", (1, 1, 1), 1.2) if feat else material("wall", C("wall"))
    frame = material("frame", C("frame"), kind="metal" if feat else "matte")
    box((8, 8, 0.1), (0, 0.5, -0.05), floor, 0, outline=False)
    box((8, 0.1, 3), (0, 1.75, 1.5), wall, 0, outline=False)
    sky = material("sky", C("sky"), emit=1.5 if feat else 1.0)
    for x in (-0.75, 0.72):
        box((0.62, 0.02, 0.72), (x, 1.695, 0.98), frame, 0)
        box((0.57, 0.02, 0.67), (x, 1.68, 0.98), sky, 0, outline=False)
        box((0.02, 0.025, 0.67), (x, 1.665, 0.98), frame, 0, outline=False)
        box((0.57, 0.025, 0.02), (x, 1.665, 0.98), frame, 0, outline=False)
    box((0.17, 0.17, 2.6), (-0.3, 1.45, 1.3), pbr("wall_plaster", (0.7, 0.7, 0.72), 2) if feat else
        material("column", C("accent")), 0.01)
    for x in (-0.55, 0.0, 0.55):
        box((0.34, 0.14, 0.015), (x, 0.9, 1.52), material("ceil", lin("#fff3da"), emit=4.0 if feat else 1.4), 0.004,
            outline=False)
    desk = pbr("desk_wood", (1, 1, 1), 2.5) if feat else material("desk", C("desk"))
    for x, y in ((-0.72, 1.15), (0.7, 1.2)):
        box((0.6, 0.28, 0.035), (x, y, 0.42), desk)
        for sx in (-0.27, 0.27):
            box((0.025, 0.25, 0.41), (x + sx, y, 0.2), frame)
        monitor(x - 0.05, y, 8 if x < 0 else -10, screen=True, z=0.437, w=0.24)
    pot = material("pot", C("accent"))
    leaf = material("leaf", C("plant"))
    cyl(0.07, 0.15, (0.6, 0.85, 0.075), pot, r2=0.09)
    rnd = random.Random(4)
    for i in range(22):
        o = blob((0.028, 0.018, 0.085), (0.6 + rnd.uniform(-0.08, 0.08), 0.85 + rnd.uniform(-0.08, 0.08),
                                         0.2 + rnd.uniform(0, 0.22)), leaf, 1)
        o.rotation_euler = (rnd.uniform(-0.6, 0.6), rnd.uniform(-0.6, 0.6), rnd.uniform(0, 3))
        if STYLE == "08_polygon_pop":
            for p in o.data.polygons:
                p.use_smooth = False
    if STYLE == "10_brick_town":
        stud = material("stud_floor", C("floor"))
        src = cyl(0.022, 0.014, (0, 0, -5), stud, 12)
        for i in range(-16, 17):
            for j in range(-22, 20):
                o = src.copy()
                o.location = (i * 0.08, j * 0.08, 0.006)
                link(o)
        for i in range(-10, 11):           # brick courses on the back wall
            for k in range(1, 22):
                box((0.155, 0.015, 0.082), (i * 0.16 + (0.08 if k % 2 else 0), 1.69, k * 0.087 - 0.03),
                    wall, 0.004) if not (abs(i * 0.16 - 0.72) < 0.34 or abs(i * 0.16 + 0.75) < 0.34) or \
                    not 0.62 < k * 0.087 < 1.36 else None


def near_desk(x0, x1, y):
    feat = STYLE == "06_feature_3d"
    desk = pbr("desk_wood", (1, 1, 1), 2.5) if feat else material("desk", C("desk"))
    frame = material("frame", C("frame"), kind="metal" if feat else "matte")
    w, cx = x1 - x0, (x0 + x1) / 2
    parts = [box((w, 0.28, 0.035), (cx, y, 0.402), desk, 0.008)]
    parts += [box((0.028, 0.24, 0.39), (x, y, 0.19), frame) for x in (x0 + 0.04, x1 - 0.04)]
    if STYLE == "10_brick_town":
        stud = material("stud_desk", C("desk"))
        for i in range(int(w / 0.06)):
            for dy in (-0.1, -0.04):
                parts.append(cyl(0.017, 0.012, (x0 + 0.03 + i * 0.06, y + dy, 0.425), stud, 12))
    return parts


def chair(x, y, heading):
    m = material("chair", C("chair"))
    R = Matrix.Rotation(math.radians(heading), 4, "Z")
    base = V(x, y, 0)
    parts = [box((0.19, 0.18, 0.035), base + V(0, 0.005, 0.245), m, 0.012, rot=(0, 0, math.radians(heading))),
             box((0.18, 0.035, 0.26), base + R @ V(0, 0.11, 0.41), m, 0.014, rot=(0, 0, math.radians(heading))),
             cyl(0.018, 0.23, base + V(0, 0.03, 0.12), material("frame", C("frame")), 12),
             cyl(0.1, 0.014, base + V(0, 0.03, 0.01), material("frame", C("frame")), 20)]
    return parts


# ---------------------------------------------------------------- camera, light, render settings
def setup_scene():
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.eevee.taa_render_samples = 96 if STYLE == "01_soft_clay" else 48
    sc.render.resolution_x, sc.render.resolution_y = SPEC["size"]
    for attr, val in (("use_shadows", True), ("use_raytracing", STYLE in ("06_feature_3d", "10_brick_town"))):
        try:
            setattr(sc.eevee, attr, val)
        except AttributeError:
            pass
    vs = sc.view_settings
    if STYLE in ("02_cel_anime", "08_polygon_pop", "10_brick_town"):
        vs.view_transform = "Standard"
    else:
        vs.view_transform = "AgX"
        vs.look = "AgX - Medium High Contrast" if STYLE == "06_feature_3d" else "None"
    vs.exposure = {"01_soft_clay": 0.2, "06_feature_3d": 0.25}.get(STYLE, 0.0)
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    col, strength = {"01_soft_clay": ("#f3d9bd", 0.55), "02_cel_anime": ("#cfe6ff", 0.25),
                     "06_feature_3d": ("#aebdd0", 0.4), "08_polygon_pop": ("#5a4fbf", 0.75),
                     "10_brick_town": ("#dfe9f5", 0.55)}[STYLE]
    bg.inputs["Color"].default_value = (*lin(col), 1)
    bg.inputs["Strength"].default_value = strength

    def sun(rx, ry, e, color, angle=20):
        l = bpy.data.lights.new("s", "SUN")
        l.energy, l.color, l.angle = e, lin(color), math.radians(angle)
        o = link(bpy.data.objects.new("s", l))
        o.rotation_euler = (math.radians(rx), math.radians(ry), 0)

    def area(loc, e, color, size, target=(0, 0, 0.6)):
        l = bpy.data.lights.new("a", "AREA")
        l.energy, l.color, l.size = e, lin(color), size
        o = link(bpy.data.objects.new("a", l))
        o.location = loc
        o.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()

    if STYLE == "02_cel_anime":
        sun(48, -32, 3.4, "#fff4e6", 1)
        for l in bpy.data.lights:
            l.use_shadow = False                 # two tones come from normals; hull shadows would stripe skin
    elif STYLE == "08_polygon_pop":
        sun(52, -28, 2.2, "#ffe9d0", 5)
        area((-1.1, 0.55, 1.2), 22, "#ff2fa0", 0.5)
        area((1.1, 0.5, 1.1), 22, "#20e0ff", 0.5)
        area((0.5, -1.6, 0.9), 8, "#ffffff", 1.0)
    else:
        warm = "#ffd9b0" if STYLE == "01_soft_clay" else "#ffe2c4"
        area((-1.0, -1.3, 1.6), 30 if STYLE != "06_feature_3d" else 26, warm, 1.0)
        area((1.2, -1.0, 0.9), 9, "#cfe0ff", 1.2)
        area((0.5, 0.9, 1.45), 16 if STYLE == "06_feature_3d" else 10, "#fff1dc", 0.4)
        if STYLE == "10_brick_town":
            sun(45, -25, 1.2, "#ffffff", 8)
    cam = bpy.data.cameras.new("cam")
    cam.sensor_fit, cam.sensor_height = "VERTICAL", 36
    co = link(bpy.data.objects.new("cam", cam))
    sc.camera = co
    if STYLE == "06_feature_3d":
        tree = bpy.data.node_groups.new("comp", "CompositorNodeTree")
        sc.compositing_node_group = tree
        tree.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
        rl = tree.nodes.new("CompositorNodeRLayers")
        gl = tree.nodes.new("CompositorNodeGlare")
        gl.inputs["Type"].default_value = "Fog Glow"
        gl.inputs["Threshold"].default_value = 1.1
        gl.inputs["Strength"].default_value = 0.6
        gl.inputs["Size"].default_value = 0.6
        out = tree.nodes.new("NodeGroupOutput")
        tree.links.new(rl.outputs["Image"], gl.inputs["Image"])
        tree.links.new(gl.outputs["Image"], out.inputs[0])


def camera(target, dist, lens=50, x=0.0, lift=0.08, focus=None):
    co = bpy.context.scene.camera
    t = Vector(target)
    co.location = t + V(x, -dist, lift)
    co.rotation_euler = (t - co.location).to_track_quat("-Z", "Y").to_euler()
    co.data.lens = lens
    if STYLE == "06_feature_3d":
        d = co.data.dof
        d.use_dof = True
        d.focus_distance = (Vector(focus or target) - co.location).length
        d.aperture_fstop = 0.75


# ---------------------------------------------------------------- the six beats
def type_arms(spread=0.2):
    return (((0.4, spread, -0.9), (1, -0.22, 0.04), (1, -0.1, -0.1)),
            ((0.4, -spread, -0.9), (1, 0.22, 0.04), (1, 0.1, -0.1)))


def show(ch, flag):
    ch["arm"].hide_render = not flag
    for o in ch["arm"].children_recursive:
        if not flag:
            o.hide_render = True
    ch["body"].hide_render = not flag


def frame(n, cast):
    me, al, my, ow = (cast[k] for k in ("me", "alex", "maya", "owen"))
    for c in cast.values():
        for o in c["arm"].children_recursive:
            o.hide_render = STYLE == "10_brick_town" and o.name.startswith("tripo")
        c["body"].hide_render = False
    parts = []
    for k in cast.values():
        place(k, (3.0, 2.0))
    tl, tr = type_arms()
    if n == 1:
        clapL = ((0.72, 0.1, -0.69), (0.55, -0.82, 0.18), (0.7, -0.2, 0.68))
        clapR = ((0.72, -0.1, -0.69), (0.55, 0.82, 0.18), (0.7, 0.2, 0.68))
        place(ow, (-0.235, 0.17), 22, head=(6, 4), L=clapL, R=clapR, smile=False, gape=True, brow=True)
        place(al, (0.075, -0.0), -38, sit=True, head=(-26, -14), L=tl, R=((0.42, -0.25, -0.86), (0.9, 0.35, 0.3), (1, 0, 0.2)), look=(-0.6, 0.6))
        place(me, (0.31, -0.1), -22, sit=True, head=(-34, -14), L=tl, R=tr, look=(-1, 0.5))
        parts += near_desk(-0.08, 0.52, -0.3) + chair(0.075, 0.02, -38) + chair(0.31, -0.08, -22)
        parts += laptop(0.34, -0.3, 100)
        parts += mug(bone_world(al, "R_Hand", True) + V(0.0, -0.035, 0.005))
        camera((0.02, 0, 0.66), 2.45, x=0.05, lift=0.16)
    elif n == 2:
        hold = ((0.35, -0.12, -0.93), (0.75, 0.42, 0.52), (0.6, 0.6, 0.1))
        place(al, (-0.135, -0.0), 14, sit=True, head=(20, 2), R=hold, L=tl, look=(1.5, 0))
        place(me, (0.14, 0.01), -14, sit=True, head=(-20, 0), L=tl, R=tr, look=(-1.5, 0))
        parts += near_desk(-0.45, 0.45, -0.31) + chair(-0.135, 0.02, 14) + chair(0.14, 0.03, -14)
        parts += mug(bone_world(al, "R_Hand", True) + V(0.012, -0.035, 0.012))
        for k in (ow, my):
            place(k, (3.0, 2.0))
        camera((0.0, 0, 0.615), 1.35, lift=0.06)
    elif n == 3:
        point = ((0.45, -0.38, -0.8), (0.72, -0.68, 0.14), (0.75, -0.62, 0.22))
        place(al, (-0.005, 0.03), -14, sit=True, head=(6, 2), R=point, L=tl, look=(0.4, 0))
        place(ow, (0.225, 0.14), -26, lean=24, head=(-14, -2), smile=True, brow=False,
              L=((0.1, 0.35, -0.92), (0.45, 0.05, -0.88), (0.6, 0, -0.8)),
              R=((0.55, -0.15, -0.82), (0.8, 0.0, -0.6), (0.9, 0, -0.3)), look=(-0.7, -0.2))
        parts += near_desk(-0.5, 0.42, -0.25) + chair(-0.005, 0.05, -14)
        parts += monitor(-0.18, -0.23, 20, screen=True, z=0.42, w=0.25)
        parts.append(box((0.17, 0.06, 0.012), (0.035, -0.31, 0.428), material("kbd", C("frame"))))
        for k in (me, my):
            place(k, (3.0, 2.0))
        camera((-0.015, 0, 0.665), 1.75, x=0.14, lift=0.14, focus=(0.05, 0.0, 0.66))
    elif n == 4:
        place(ow, (0.035, 0.0), 0, head=(0, -3), wide=1.9, brow=True, gape=True, look=(0, 0),
              L=((0.1, 0.3, -0.95), (0.4, 0.0, -0.9), (0.5, 0, -0.9)),
              R=((0.1, -0.3, -0.95), (0.4, 0.0, -0.9), (0.5, 0, -0.9)))
        place(al, (-0.245, 0.17), 30, sit=True, z=0.06, head=(18, 2), L=tl, R=tr, look=(1.4, 0), lids=True)
        for k in (me, my):
            place(k, (3.0, 2.0))
        hz = bone_world(ow, "Head").z
        camera((0.012, 0, hz + 0.012), 0.86, lens=70, lift=0.0, focus=(0.035, -0.06, hz + 0.05))
    elif n == 5:
        place(me, (-0.155, -0.08), 6, sit=True, head=(4, 12), L=tl, R=tr, look=(0, -1))
        place(ow, (0.185, 0.0), -30, sit=True, head=(78, -22), L=tl, R=tr, wide=1.35, brow=True, gape=True,
              look=(1.2, 0.8))
        place(my, (-0.005, 0.3), 0, head=(0, 7), look=(0.3, -0.5), lids=False)
        parts += near_desk(-0.46, 0.46, -0.32) + chair(-0.155, -0.06, 6) + chair(0.185, 0.02, -30)
        parts += laptop(-0.16, -0.32, 102) + monitor(0.36, -0.28, -38, screen=False, z=0.42, w=0.2)
        place(al, (3.0, 2.0))
        camera((0.01, 0, 0.665), 2.15, lift=0.2, focus=(-0.05, 0.0, 0.7))
    elif n == 6:
        close = (((0.48, 0.24, -0.84), (1, -0.18, 0.16), (1, -0.1, -0.25)),
                 ((0.48, -0.24, -0.84), (1, 0.18, 0.16), (1, 0.1, -0.25)))
        place(me, (-0.035, -0.03), 0, sit=True, head=(0, -2), L=close[0], R=close[1], lids=True, look=(0, 0))
        place(my, (0.17, 0.33), -10, head=(-2, 5), look=(-0.2, -0.3))
        parts += near_desk(-0.46, 0.46, -0.28) + chair(-0.035, -0.01, 0)
        parts += laptop(-0.035, -0.28, 27)
        for k in (al, ow):
            place(k, (3.0, 2.0))
        camera((0.01, 0, 0.665), 1.8, lift=0.13, focus=(-0.035, -0.08, 0.7))
    return parts


def main():
    global STYLE
    for style in STYLES:
        STYLE = style
        t0 = time.time()
        bpy.ops.wm.read_factory_settings(use_empty=True)
        MATS.clear()
        setup_scene()
        build_set()
        cast = {w: build_char(w) for w in ("me", "alex", "maya", "owen")}
        built = time.time() - t0
        out = os.path.join(M, "blender", "raw", style)
        os.makedirs(out, exist_ok=True)
        for n in FRAMES:
            parts = frame(n, cast)
            bpy.context.scene.render.filepath = os.path.join(out, f"f{n}.png")
            bpy.ops.render.render(write_still=True)
            for o in parts:
                bpy.data.objects.remove(o)
        secs = round(time.time() - t0, 1)
        print(f"STYLE {style} build={built:.1f}s total={secs}s")
        if len(FRAMES) == 6:
            with open(os.path.join(M, "times", style + ".json"), "w") as f:
                json.dump({"engine": f"Blender {bpy.app.version_string} EEVEE", "seconds": secs, "notes": ""}, f)


main()
