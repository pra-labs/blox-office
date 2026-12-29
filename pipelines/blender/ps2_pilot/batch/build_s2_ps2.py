"""Build S2 ps2_reels episodes with the approved ep105 wiring: cast swap (script mapping), zone, camera push, lens snap.

    python batch/build_s2_ps2.py ep101 ep103 ...   (skips ep105, which is already built)
Writes pipelines/blender/ps2_pilot/<ep>/ (dialogue.json, vo.wav, vo_norm.wav, timeline.json, story.py, mix.json, script.md).
"""
import json, os, re, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
PILOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import make_skeleton as mk
import motion
S2 = "/Users/abhipro/Developer/Github/blox-office/staging/scripts-bank/ps2_s2_s5_prep/s2"
PY = os.path.expanduser("~/.roblox-shorts-venv/bin/python")
FF = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"
LIB = json.load(open(os.path.expanduser("~/.claude/skills/ps2-story-shorts/library/library.json")))["characters"]
ep105_cast = json.load(open(os.path.join(PILOT, "ep105", "dialogue.json")))["cast"]
SWAP_OLD = 'sets.cast({"Leo": "boss", "Sam": "office_guy", "Mia": "businesswoman", "Ravi": "skater_guy"}, CLIPS)'
SWAP_NEW = 'sets.cast({"Leo": "boss", "Sam": "office_guy", "Mia": "young_woman", "Ravi": "jersey_guy"}, CLIPS)'
ZONE_ANCHOR = 'sets.lib_prop("water_cooler", (-2.9, 0.4, 0), rot_deg=90)\n'

def pack_dir(ep):
    return [os.path.join(S2, d) for d in os.listdir(S2) if d.startswith(ep + "-")][0]

def build(ep):
    src = pack_dir(ep)
    dst = os.path.join(PILOT, ep); os.makedirs(dst, exist_ok=True)
    zone = json.load(open(os.path.join(src, "beats_stub.json")))["primary_set"]
    for f in ["timeline.json", "dialogue.json", "script.md", "vo.wav"]:
        pass
    d = json.load(open(os.path.join(src, "dialogue.json")))
    d["cast"] = ep105_cast
    json.dump(d, open(os.path.join(dst, "dialogue.json"), "w"), indent=1)
    subprocess.run([PY, os.path.expanduser("~/.claude/skills/ps2-story-shorts/scripts/dialogue.py"), "dialogue.json", "--engine", "kokoro"],
                   cwd=dst, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    F = subprocess.run([FF, "-hide_banner", "-i", os.path.join(dst, "vo.wav"), "-af", "loudnorm=I=-16:TP=-2:LRA=11:print_format=json", "-f", "null", "-"], capture_output=True, text=True).stderr
    m = json.loads(F[F.index("{"): F.rindex("}") + 1])
    lf = ("loudnorm=I=-16:TP=-2:LRA=11:measured_I=%s:measured_TP=%s:measured_LRA=%s:measured_thresh=%s:offset=%s:linear=true"
          % (m["input_i"], m["input_tp"], m["input_lra"], m["input_thresh"], m["target_offset"]))
    subprocess.run([FF, "-hide_banner", "-loglevel", "error", "-y", "-i", os.path.join(dst, "vo.wav"), "-af", lf, "-ar", "24000",
                    os.path.join(dst, "vo_norm.wav")], check=True)
    tl = json.load(open(os.path.join(dst, "timeline.json")))
    shutil.copy(os.path.join(src, "script.md"), os.path.join(dst, "script.md"))
    json.dump([["vo.wav", 0, 1.0]], open(os.path.join(dst, "mix.json"), "w"))
    rows = {r["shot_index"]: r for r in motion.plan_for(src)}
    cuts = [s["t0"] for s in tl["shots"][1:]]
    tpl = open(mk.STORY_TEMPLATE, encoding="utf-8").read()
    head, rest = tpl.split("# ================================================================== shots", 1)
    _, tail = rest.split("# ---- look + checks + render", 1)
    body = head + mk.shot_block(tl) + "\n# ---- look + checks + render" + tail
    assert body.count(SWAP_OLD) == 1, "cast line not found in template"
    body = body.replace(SWAP_OLD, SWAP_NEW)
    assert body.count(ZONE_ANCHOR) == 1
    body = body.replace(ZONE_ANCHOR, ZONE_ANCHOR + 'import sys as _s; _s.path.insert(0, "%s")\nimport zones as _zones\n_zones.apply_zone("%s")\n' % (HERE, zone))
    def push_fix(mm):
        n = int(mm.group(1)); push = 0.1 + motion.push_for(rows[n]) if n in rows else 0.1
        return f'stage.single("s{n:02d}", {mm.group(2)}, size="medium", side=-15, push={push:.2f})'
    body = re.sub(r'stage\.single\("s(\d{2})", ("\w+"), size="medium", side=-15\)', push_fix, body)
    whip = ("import sys as _s2; _s2.path.insert(0, '%s')\nimport transitions as _tr\n"
            "_tr.apply_cut_whip_fov(bpy.context.scene.camera, %r, base_lens=36.0, punch_lens=40.0, window_s=0.16)\n\n" % (os.path.join(PILOT, "_shared"), cuts))
    body = body.replace("# ---- look + checks + render", whip + "# ---- look + checks + render", 1)
    body = body.replace('stage.finish("ep25")', f'stage.finish("{ep}")').replace("Ep25", ep.upper()).replace("EP25", ep.upper())
    open(os.path.join(dst, "story.py"), "w", encoding="utf-8").write(body)
    subprocess.run([PY, os.path.join(HERE, "..", "_shared", "captions_ass.py"), dst, "--vo", os.path.join(dst, "vo.wav"),
                    "--timeline", os.path.join(dst, "timeline.json"), "--out", os.path.join(dst, "captions_v2.ass")], check=True, capture_output=True)
    return zone, len(tl["shots"])

if __name__ == "__main__":
    for ep in sys.argv[1:]:
        if ep == "ep105":
            continue
        z, n = build(ep)
        print(ep, z, n, "built", flush=True)
