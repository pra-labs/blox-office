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
