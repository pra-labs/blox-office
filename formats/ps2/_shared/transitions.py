"""Reusable PS2 transitions & beat-polish helper module (does NOT modify upstream skill).
Adds:
  1. FOV whip / snap-zoom ramps across shot-cut boundaries.
  2. Gated handheld camera shake (calm during setup, punchy on climax).
  3. Brief alarm/escalation light-energy & tint pulses (no hide_render pops).
  4. Diegetic 3D status banner/board prop that flips color/text on a beat frame.
"""
import bpy
import math


def _fps():
    return bpy.context.scene.render.fps


def apply_cut_whip_fov(cam, cut_times_s, base_lens=26.0, punch_lens=31.0, window_s=0.16):
    """Keyframe a smooth 3-5 frame lens snap/whip around each cut boundary."""
    fps = _fps()
    cam_data = cam.data
    cam_data.lens = base_lens
    for ct in cut_times_s:
        f_mid = int(round(ct * fps))
        f_pre = max(1, int(round((ct - window_s) * fps)))
        f_post = int(round((ct + window_s) * fps))
        for f, val in [(f_pre, base_lens), (f_mid, punch_lens), (f_post, base_lens)]:
            cam_data.lens = val
            cam_data.keyframe_insert(data_path="lens", frame=f)


def add_gated_shake(cam, intensity_windows_s, base_amp=0.002, peak_amp=0.014, step_s=0.25):
    """Add smooth procedural handheld drift/shake keyed inside calm vs. peak windows."""
    fps = _fps()
    end_f = bpy.context.scene.frame_end
    step_f = max(2, int(round(step_s * fps)))
    for f in range(1, end_f + 1, step_f):
        t = f / fps
        amp = base_amp
        for t0, t1 in intensity_windows_s:
            if t0 <= t <= t1:
                amp = peak_amp
                break
        rx = cam.rotation_euler[0] + math.sin(t * 9.3) * amp
        ry = cam.rotation_euler[1] + math.cos(t * 7.7) * amp * 0.7
        rz = cam.rotation_euler[2] + math.sin(t * 11.1) * amp * 0.5
        cam.rotation_euler = (rx, ry, rz)
        cam.keyframe_insert(data_path="rotation_euler", frame=f)


def add_alarm_pulse(energy_peak=140.0, energy_base=55.0, pulse_windows_s=(), alert_color=(1.0, 0.25, 0.2)):
    """Pulse office ceiling area/point lights on escalation beats (no hide_render pops)."""
    fps = _fps()
    lights = [o for o in bpy.data.objects if o.type == "LIGHT"]
    for lt in lights:
        orig_color = tuple(lt.data.color)
        for t0, t1 in pulse_windows_s:
            f0 = max(1, int(round(t0 * fps)))
            fm = int(round(((t0 + t1) * 0.5) * fps))
            f1 = int(round(t1 * fps))
            for f, eng, col in [(f0, energy_base, orig_color), (fm, energy_peak, alert_color), (f1, energy_base, orig_color)]:
                lt.data.energy = eng
                lt.data.color = col
                lt.data.keyframe_insert(data_path="energy", frame=f)
                lt.data.keyframe_insert(data_path="color", frame=f)


def add_status_board(name="CertStatusBoard", loc=(0.0, 4.45, 2.05), switch_t=23.0):
    """Create a diegetic wall-mounted status panel that flips green -> red at switch_t."""
    fps = _fps()
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    board = bpy.context.active_object
    board.name = name
    board.scale = (1.6, 0.08, 0.55)
    mat = bpy.data.materials.new(name=name + "_Mat")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    board.data.materials.append(mat)

    f_sw = max(2, int(round(switch_t * fps)))
    if bsdf:
        for f, col, emit in [
            (1, (0.12, 0.92, 0.35, 1.0), 1.8),
            (f_sw - 2, (0.12, 0.92, 0.35, 1.0), 1.8),
            (f_sw, (1.0, 0.14, 0.12, 1.0), 4.5),
        ]:
            bsdf.inputs["Base Color"].default_value = col
            bsdf.inputs["Base Color"].keyframe_insert(data_path="default_value", frame=f)
            if "Emission Color" in bsdf.inputs:
                bsdf.inputs["Emission Color"].default_value = col
                bsdf.inputs["Emission Color"].keyframe_insert(data_path="default_value", frame=f)
                bsdf.inputs["Emission Strength"].default_value = emit
                bsdf.inputs["Emission Strength"].keyframe_insert(data_path="default_value", frame=f)
    return board
