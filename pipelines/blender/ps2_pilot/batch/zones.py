"""Office zone dressing for the PS2 office set: dev_floor, server_room, conference_room, pantry_cooler.

    import zones
    zones.apply_zone("server_room")

Call it inside a scene built by batch/story_template.py, after sets.room(name="Office"), sets.ceiling_panels and
ps2.lights("office"). apply_zone(zone_id):
  1. recolours the room shell (Office_Wall, Office_Carpet, Office_Tiles) by rescaling the packed textures,
  2. tints the ceiling panel lights, the sun and the world ambient,
  3. removes the template's default props inside the room footprint (meshes only; characters and the room shell are kept),
  4. places the zone's props (library props from sets.lib_prop, plus simple boxes).
Apply once per scene.
"""
import bmesh, os, random, sys
from mathutils import Vector

SKILL = os.environ.get("PS2_SKILL", os.path.expanduser("~/.claude/skills/ps2-story-shorts"))
sys.path.insert(0, os.path.join(SKILL, "scripts"))
import bpy
import kit, sets

# footprint of the template office: sets.room(-3.2, 3.2, -2.6, 4.6)
ROOM = (-3.2, 3.2, -2.6, 4.6)

ZONES = {
    "dev_floor": dict(wall=(0.66, 0.71, 0.78), carpet=(0.20, 0.24, 0.31), ceiling=(0.80, 0.82, 0.86),
                      light=(0.92, 0.96, 1.00), light_energy=1.0, ambient=(0.92, 0.96, 1.00), ambient_k=1.0),
    "server_room": dict(wall=(0.20, 0.23, 0.27), carpet=(0.15, 0.16, 0.18), ceiling=(0.30, 0.32, 0.35),
                        light=(0.70, 0.92, 1.00), light_energy=0.55, ambient=(0.70, 0.85, 0.95), ambient_k=0.6),
    "conference_room": dict(wall=(0.80, 0.72, 0.58), carpet=(0.30, 0.42, 0.40), ceiling=(0.88, 0.86, 0.80),
                            light=(1.00, 0.90, 0.74), light_energy=1.1, ambient=(1.00, 0.92, 0.80), ambient_k=1.0),
    "pantry_cooler": dict(wall=(0.86, 0.84, 0.76), carpet=(0.60, 0.58, 0.54), ceiling=(0.90, 0.90, 0.88),
                          light=(1.00, 0.96, 0.88), light_energy=1.05, ambient=(1.00, 0.97, 0.90), ambient_k=1.0),
}


# ------------------------------------------------------------------ shell, lights
def _set_texture_mean(mat_name, target):
    """Rescale a packed noise texture so its mean colour becomes `target` (keeps the grain)."""
    m = bpy.data.materials.get(mat_name)
    img = next((n.image for n in m.node_tree.nodes if n.type == 'TEX_IMAGE' and n.image), None) if m else None
    if img is None:
        return
    px = list(img.pixels)
    n = len(px) // 4
    for c in range(3):
        mean = sum(px[c::4]) / n
        f = target[c] / max(mean, 1e-4)
        px[c::4] = [v * f for v in px[c::4]]
    img.pixels = px
    img.update()


def _recolour_shell(z):
    _set_texture_mean("Office_Wall", z["wall"])
    _set_texture_mean("Office_Carpet", z["carpet"])
    _set_texture_mean("Office_Tiles", z["ceiling"])
    panel = bpy.data.materials.get("Panel")
    if panel:
        panel.node_tree.nodes["Principled BSDF"].inputs["Emission Color"].default_value = (*z["light"], 1.0)


def _tint_lights(z):
    for ld in bpy.data.lights:
        if "zone_base_energy" not in ld:
            ld["zone_base_energy"] = ld.energy
            ld["zone_base_color"] = tuple(ld.color)
        if ld.name.startswith("PanelLight"):
            ld.color = z["light"]
            ld.energy = ld["zone_base_energy"] * z["light_energy"]
        elif ld.type == 'SUN':
            base = ld["zone_base_color"]
            ld.color = tuple(b * t for b, t in zip(base, z["light"]))
    w = bpy.context.scene.world
    if w and w.node_tree:
        bg = w.node_tree.nodes.get("Background")
        if bg:
            if "zone_base_color" not in w:
                w["zone_base_color"] = tuple(bg.inputs[0].default_value)[:3]
            base = w["zone_base_color"]
            bg.inputs[0].default_value = tuple(b * t for b, t in zip(base, z["ambient"])) + (1.0,)
            if "zone_base_strength" not in w:
                w["zone_base_strength"] = float(bg.inputs[1].default_value)
            bg.inputs[1].default_value = w["zone_base_strength"] * z["ambient_k"]


# ------------------------------------------------------------------ template props
def _is_structure(o):
    return o.name.startswith(("Office_", "Panel", "Cam", "PS2_"))


def _is_character(o):
    if o.type == 'ARMATURE' or (o.parent is not None and o.parent.type == 'ARMATURE'):
        return True
    return any(m.type == 'ARMATURE' for m in o.modifiers)


def _strip_template_props():
    """Delete mesh props inside the office footprint, and empties left empty by that. Keeps room shell, lights,
    camera and any armature-bound character."""
    gone = []
    for o in bpy.data.objects:
        if o.type != 'MESH' or _is_structure(o) or _is_character(o):
            continue
        mn, mx = kit.bbox([o])
        cx, cy = (mn.x + mx.x) / 2, (mn.y + mx.y) / 2
        if ROOM[0] < cx < ROOM[1] and ROOM[2] < cy < ROOM[3]:
            gone.append(o)
    doomed = set(gone)
    for o in list(bpy.data.objects):
        if o.type == 'EMPTY' and not _is_structure(o) and o.children and all(
                c in doomed for c in o.children_recursive if c.type == 'MESH') and not any(
                _is_character(c) for c in o.children_recursive):
            doomed.add(o)
    for o in doomed:
        bpy.data.objects.remove(o, do_unlink=True)
    return len(doomed)


# ------------------------------------------------------------------ simple built pieces
def _box_mesh(name, boxes, mats):
    """boxes: [(centre, size, material_index)], merged into one object with the given material slots."""
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    for c, s, mi in boxes:
        r = bmesh.ops.create_cube(bm, size=1.0)
        for v in r["verts"]:
            v.co = Vector((v.co.x * s[0] + c[0], v.co.y * s[1] + c[1], v.co.z * s[2] + c[2]))
        for f in {f for v in r["verts"] for f in v.link_faces}:
            f.material_index = mi
    bm.to_mesh(me)
    bm.free()
    for m in mats:
        me.materials.append(m)
    o = bpy.data.objects.new(name, me)
    kit.sc.collection.objects.link(o)
    return o


# ------------------------------------------------------------------ zone prop lists
def _dev_floor(z):
    # reference office cubicle (story_template.py positions) plus a second desk on the west side
    sets.lib_prop("office_desk", (0.0, 2.25, 0), rot_deg=180)
    sets.lib_prop("office_chair", (-0.25, 3.05, 0), rot_deg=0)
    sets.lib_prop("office_desk", (-2.25, -0.9, 0), rot_deg=90)
    sets.lib_prop("office_chair", (-1.55, -0.9, 0), rot_deg=-90)
    sets.lib_prop("filing_cabinet", (2.95, 1.0, 0), rot_deg=-90)
    sets.lib_prop("filing_cabinet", (2.95, 1.45, 0), rot_deg=-90)
    sets.lib_prop("office_plant", (-2.75, 4.15, 0))
    sets.lib_prop("office_plant", (2.8, 4.15, 0), size=1.2)
    sets.lib_prop("water_cooler", (-2.9, 0.4, 0), rot_deg=90)


def _server_room(z):
    rng = random.Random(55)
    body = kit.mat("Zone_RackBody", (0.07, 0.08, 0.10), rough=0.55)
    green = kit.mat("Zone_LedGreen", (0.1, 1.0, 0.3), rough=0.4, emit=(0.1, 1.0, 0.3), strength=6.0)
    amber = kit.mat("Zone_LedAmber", (1.0, 0.6, 0.1), rough=0.4, emit=(1.0, 0.6, 0.1), strength=6.0)
    boxes = []
    for y in (-1.4, -0.5, 0.4, 1.3):                      # four 2.0 m racks on the east wall, fronts facing -X
        boxes.append(((2.55, y, 1.0), (0.7, 0.6, 2.0), 0))
        for row in range(16):
            for col in range(-2, 3):
                mi = 1 if rng.random() < 0.8 else 2
                boxes.append(((2.19, y + col * 0.1, 0.3 + row * 0.1), (0.02, 0.03, 0.03), mi))
    _box_mesh("Zone_Racks", boxes, [body, green, amber])


def _conference_room(z):
    wood = kit.mat("Zone_Wood", (0.42, 0.30, 0.20), rough=0.7)
    white = kit.mat("Zone_Whiteboard", (0.92, 0.92, 0.90), rough=0.3)
    steel = kit.mat("Zone_Steel", (0.40, 0.42, 0.45), rough=0.4)
    _box_mesh("Zone_LongTable", [((0, 0.9, 0.745), (2.6, 1.1, 0.05), 0),
                                 ((-1.1, 0.9, 0.36), (0.08, 0.9, 0.72), 0),
                                 ((1.1, 0.9, 0.36), (0.08, 0.9, 0.72), 0)], [wood])
    for x in (-0.9, 0.0, 0.9):                             # three chairs each side, north side faces -Y, south faces +Y
        sets.lib_prop("office_chair", (x, 1.95, 0), rot_deg=0)
        sets.lib_prop("office_chair", (x, -0.15, 0), rot_deg=180)
    _box_mesh("Zone_Whiteboard", [((0, 3.9, 1.45), (1.8, 0.04, 1.1), 0),
                                  ((-0.85, 3.9, 0.45), (0.05, 0.05, 0.9), 1),
                                  ((0.85, 3.9, 0.45), (0.05, 0.05, 0.9), 1),
                                  ((0, 3.9, 0.03), (1.9, 0.5, 0.05), 1)], [white, steel])


def _pantry_cooler(z):
    cab = kit.mat("Zone_CounterCab", (0.62, 0.50, 0.36), rough=0.7)
    top = kit.mat("Zone_CounterTop", (0.20, 0.20, 0.22), rough=0.4)
    fridge = kit.mat("Zone_Fridge", (0.90, 0.90, 0.92), rough=0.35)
    handle = kit.mat("Zone_Handle", (0.50, 0.50, 0.52), rough=0.3)
    table = kit.mat("Zone_Laminate", (0.85, 0.82, 0.74), rough=0.5)
    _box_mesh("Zone_Counter", [((-2.75, 0.4, 0.43), (0.6, 2.0, 0.86), 0),
                               ((-2.75, 0.4, 0.885), (0.64, 2.06, 0.04), 1)], [cab, top])
    _box_mesh("Zone_Fridge", [((2.55, 3.9, 0.9), (0.7, 0.7, 1.8), 0),
                              ((2.18, 3.75, 1.1), (0.03, 0.03, 0.6), 1)], [fridge, handle])
    _box_mesh("Zone_BreakTable", [((0.6, 0.6, 0.73), (0.9, 0.9, 0.04), 0),
                                  ((0.6, 0.6, 0.36), (0.1, 0.1, 0.72), 0)], [table])
    sets.lib_prop("office_chair", (0.6, -0.05, 0), rot_deg=180)
    sets.lib_prop("office_chair", (0.6, 1.45, 0), rot_deg=0)
    sets.lib_prop("water_cooler", (-2.9, -1.9, 0), rot_deg=90)
    sets.lib_prop("office_plant", (2.8, -1.9, 0), size=1.2)


PLACE = {"dev_floor": _dev_floor, "server_room": _server_room,
         "conference_room": _conference_room, "pantry_cooler": _pantry_cooler}


def apply_zone(zone_id):
    if zone_id not in ZONES:
        raise ValueError("unknown zone %r; one of %s" % (zone_id, sorted(ZONES)))
    z = ZONES[zone_id]
    _recolour_shell(z)
    _tint_lights(z)
    _strip_template_props()
    PLACE[zone_id](z)
    return zone_id
