"""Subtle reaction punch-in: a slow lens push (no camera move, so the cut guard is unaffected).

Call inside a shot's camera setup. Lens goes lens0 -> lens1 over [t0, t1] with ease, then holds to the shot's end.
    from punch_in import punch_in
    punch_in(cam_obj, t0=12.1, t1=12.9, lens0=30, lens1=33)
"""
FPS = 30


def punch_in(cam, t0, t1, lens0=30.0, lens1=33.0, hold_to=None, fps=FPS):
    f0, f1 = max(1, round(t0 * fps) + 1), max(2, round(t1 * fps) + 1)
    steps = 4
    for i in range(steps + 1):
        u = i / steps
        e = u * u * (3 - 2 * u)       # smoothstep
        cam.data.lens = lens0 + (lens1 - lens0) * e
        cam.data.keyframe_insert(data_path="lens", frame=round(f0 + (f1 - f0) * u))
    if hold_to is not None:
        cam.data.lens = lens1
        cam.data.keyframe_insert(data_path="lens", frame=round(hold_to * fps) + 1)
