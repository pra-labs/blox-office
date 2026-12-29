"""Per-shot motion plan for PS2 story packs, read from beats_stub.json.

Active packs (backend ps2_reels or blender_roblox) use shot keys
name, t0, t1, speaker, mocap_clip, camera_motion, transition_in,
caption_safe_zone. shot_index/start_sec/end_sec/set/backend/source exist only
on roblox_studio (inactive) packs, so t0/t1 are the fallback for start/end and
the shot's 1-based position is the fallback for shot_index. Pure stdlib, no bpy.

Usage:
  python3 motion.py <pack_dir> [<pack_dir> ...]   # print first 8 plan rows each
  python3 motion.py --census <s2_root>            # distinct values over active packs
"""
import json
import sys
from collections import Counter
from pathlib import Path

ACTIVE_BACKENDS = ("ps2_reels", "blender_roblox")

# Camera push-in factor (fraction of dolly distance). 0 for everything else.
PUSH_FACTORS = {"push_in": 0.12, "slow_push": 0.08, "slow_push_in": 0.08}
PUSH_MAX = 0.15

# Supported transitions only: hard_cut, or a short lens whip (apply_cut_whip_fov
# in _shared/transitions.py, defaults base 26 / punch 31 / window 0.16 s).
TRANSITION_OPTIONS = {
    "hard_cut": {"option": "hard_cut"},
    "fov_punch": {"option": "lens_whip", "base_lens": 26.0, "punch_lens": 31.0, "window_s": 0.16},
    "whip": {"option": "lens_whip", "base_lens": 26.0, "punch_lens": 31.0, "window_s": 0.16},
}
FALLBACK_TRANSITION = "hard_cut"


def load_pack(pack_dir):
    data = json.loads((Path(pack_dir) / "beats_stub.json").read_text(encoding="utf-8"))
    return data.get("backend"), data["shots"]


def plan_for(pack_dir):
    """Return [{shot_index, start_sec, end_sec, camera_motion, transition_in}, ...]."""
    _, shots = load_pack(pack_dir)
    rows = []
    for pos, s in enumerate(shots, 1):
        rows.append({
            "shot_index": s.get("shot_index", pos),
            "start_sec": float(s["start_sec"] if "start_sec" in s else s["t0"]),
            "end_sec": float(s["end_sec"] if "end_sec" in s else s["t1"]),
            "camera_motion": s["camera_motion"],
            "transition_in": s["transition_in"],
        })
    return rows


def push_for(shot):
    """Push-in factor in [0.0, 0.15] for a plan row or raw shot dict."""
    factor = PUSH_FACTORS.get(shot.get("camera_motion"), 0.0)
    return min(max(factor, 0.0), PUSH_MAX)


def transition_option(value):
    """Map transition_in to a supported option dict; unknown values fall back to hard_cut."""
    return TRANSITION_OPTIONS.get(value, TRANSITION_OPTIONS[FALLBACK_TRANSITION])


def cut_times(rows):
    """Start times of shots whose transition is a lens whip, for apply_cut_whip_fov."""
    return [r["start_sec"] for r in rows if transition_option(r["transition_in"])["option"] == "lens_whip"]


def _active_packs(s2_root):
    for f in sorted(Path(s2_root).glob("ep1*/beats_stub.json")):
        backend, _ = load_pack(f.parent)
        if backend in ACTIVE_BACKENDS:
            yield f.parent


def _census(s2_root):
    cam, trans, unmapped, packs, shots = Counter(), Counter(), Counter(), 0, 0
    for pack in _active_packs(s2_root):
        packs += 1
        for r in plan_for(pack):
            shots += 1
            cam[r["camera_motion"]] += 1
            trans[r["transition_in"]] += 1
            if r["transition_in"] not in TRANSITION_OPTIONS:
                unmapped[r["transition_in"]] += 1
    print(f"active packs: {packs}  shots: {shots}")
    print("camera_motion:", dict(cam.most_common()))
    print("transition_in:", dict(trans.most_common()))
    print("transition_in unmapped (-> hard_cut):", dict(unmapped))


def _dry_run(pack_dir, limit=8):
    pack_dir = Path(pack_dir)
    backend, _ = load_pack(pack_dir)
    rows = plan_for(pack_dir)
    print(f"== {pack_dir.name} backend={backend} shots={len(rows)}")
    print(f"{'idx':>4} {'start':>7} {'end':>7} {'camera_motion':<20} {'transition_in':<14} {'push':>5} option")
    for r in rows[:limit]:
        print(f"{r['shot_index']:>4} {r['start_sec']:>7.2f} {r['end_sec']:>7.2f} "
              f"{r['camera_motion']:<20} {r['transition_in']:<14} {push_for(r):>5.2f} "
              f"{transition_option(r['transition_in'])['option']}")


if __name__ == "__main__":
    args = sys.argv[1:]
    if not args:
        print(__doc__)
    elif args[0] == "--census":
        _census(args[1])
    else:
        for d in args:
            _dry_run(d)
