"""Create a ps2 episode skeleton (ps2_pilot/<epNN>/) from a sdet skeleton: dialogue.json, voice + timeline, story.py.

    python batch/make_skeleton.py <skeleton_dir_name> <epNN>      e.g. ep26-the-three-am-pager-crown ep26

Cast/voices and the staging pattern come from ep25 (the approved template). Each shot's camera is a two_shot of its
two speakers (single for one speaker), with a punch-in on the second line and Mixamo gestures on each line.
Render and finish are separate (see batch/run_episode.sh).
"""
import json, os, re, shutil, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
PILOT = os.path.dirname(HERE)
SKEL = os.path.join(PILOT, "skeletons", "sdet_reels")
TEMPLATE = os.path.join(PILOT, "ep25_v1_fail")  # cast source only (archived)
STORY_TEMPLATE = os.path.join(HERE, "story_template.py")
PY = os.path.expanduser("~/.roblox-shorts-venv/bin/python")
SKILL_DIALOGUE = os.path.expanduser("~/.claude/skills/ps2-story-shorts/scripts/dialogue.py")
CAST = {
    "LEO": {"elevenlabs": "pNInz6obpgDQGcFmaJgB", "kokoro": "am_adam", "settings": [0.4, 0.8, 0.45]},
    "SAM": {"elevenlabs": "TX3LPaxmHKxFdv7VOQHJ", "kokoro": "am_puck", "settings": [0.4, 0.8, 0.4]},
    "MIA": {"elevenlabs": "hpp4J3VqNfWAUOO0d1Us", "kokoro": "af_bella", "settings": [0.5, 0.8, 0.35]},
    "RAVI": {"elevenlabs": "bIHbv24MWmeRgasZH58o", "kokoro": "am_michael", "settings": [0.55, 0.75, 0.15]},
}


def dialogue_from_skeleton(tl, cast):
    """One dialogue shot per spoken line: a single close camera per speaker (two-shots fail in this office)."""
    shots, n = [], 0
    for s in tl["shots"]:
        for j, l in enumerate(s["lines"]):
            n += 1
            d = {"name": f"s{n:02d}", "lines": [{"who": l["who"], "text": l["text"], "pre": 0.0}], "after": 1.8}
            if n == 1:
                d["lead"] = 1.0
            shots.append(d)
    return {"title": "", "cast": cast, "shots": shots}


def shot_block(tl):
    out = ["# ================================================================== shots (generated: one shot per line)"]
    gest = ["# ---- gestures (Mixamo) on the line, back to rest at the shot end"]
    n = 0
    for s in tl["shots"]:
        for j, l in enumerate(s["lines"]):
            n += 1
            name = f"s{n:02d}"
            who = l["who"].title()
            out.append(f'stage.single("{name}", "{who}", size="medium", side=-15)')
            if n % 2 == 0:   # reaction shots get a subtle lens push over the line
                out.append(f'punch_in(bpy.context.scene.camera, {l["t"]:.3f}, {l["t"] + 0.9:.3f}, 28, 31, hold_to=stage.span("{name}")[1])')
            sitting = l["who"] == "LEO"
            clip = "Sitting_Talk_Loop" if sitting else "Talk_Loop"
            rest = "Sitting_Idle_Loop" if sitting else "Idle_Loop"
            gest.append(f'gesture("{who}", "{clip}", {l["t"]:.3f}, "{rest}", stage.span("{name}")[1])')
    gdef = ["def gesture(name, clip, t, back, shot_end, scale=1.0):",
            "    act(name, clip, t, blend=0.25, scale=scale)",
            "    act(name, back, shot_end, blend=0.0)", ""]
    return "\n".join(out) + "\n\n" + "\n".join(gdef + gest) + "\n"


def make(skel_dir, ep):
    src = os.path.join(SKEL, skel_dir)
    dst = os.path.join(PILOT, ep)
    os.makedirs(dst, exist_ok=True)
    tl_skel = json.load(open(os.path.join(src, "timeline.json")))
    shutil.copy(os.path.join(src, "script.md"), os.path.join(dst, "script.md"))
    target = float(tl_skel["end"])
    d = dialogue_from_skeleton(tl_skel, CAST)
    d["title"] = skel_dir
    after = 1.8
    for _ in range(4):   # tune the pause after each shot until the voice track matches the skeleton length
        for sh in d["shots"]:
            sh["after"] = round(after, 2)
        json.dump(d, open(os.path.join(dst, "dialogue.json"), "w"), indent=1)
        subprocess.run([PY, SKILL_DIALOGUE, "dialogue.json", "--engine", "kokoro"], cwd=dst, check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        end = json.load(open(os.path.join(dst, "timeline.json")))["end"]
        if abs(end - target) <= 0.3:
            break
        after = max(0.4, after + (target - end) / len(d["shots"]))
    tl = json.load(open(os.path.join(dst, "timeline.json")))
    tpl = open(STORY_TEMPLATE, encoding="utf-8").read()
    head, rest = tpl.split("# ================================================================== shots", 1)
    _, tail = rest.split("# ---- look + checks + render", 1)
    body = head + shot_block(tl) + "\n# ---- look + checks + render" + tail
    title = skel_dir.split("-", 1)[1].replace("-", " ").title()
    doc = (f'"""{ep.upper()} {title} - PS2 cutscene ({tl["end"]:.1f} s, {len(tl["shots"])} shots). '
           'Built on the EP24 v2 office set + _shared helpers.\n\n'
           'Run: blender -b --factory-startup -P story.py -- out build|preview|final\n"""')
    body = re.sub(r'^""".*?"""', doc, body, count=1, flags=re.S)
    body = body.replace('stage.finish("ep25")', f'stage.finish("{ep}")')
    body = body.replace("Ep25", ep.upper()).replace("EP25", ep.upper())
    body = body.replace("from punch_in import punch_in", "from punch_in import punch_in\n")
    open(os.path.join(dst, "story.py"), "w", encoding="utf-8").write(body)
    json.dump([["vo.wav", 0, 1.0]], open(os.path.join(dst, "mix.json"), "w"))
    print(f"{ep}: end {tl['end']:.2f}s, shots {len(tl['shots'])}")


if __name__ == "__main__":
    make(sys.argv[1], sys.argv[2])
