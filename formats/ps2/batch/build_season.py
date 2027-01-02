"""Season-generic PS2 builder (S2-S5). Cast comes from each pack's script "Cast mapping" line; unmapped packs get a
deterministic rotation from ARCHETYPES (distinct from the previous episode). Writes cast_resolved.json per pack.

    python batch/build_season.py <s2|s3|s4|s5> <ep_id> [more ep ids]
"""
import json, os, re, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); PILOT = os.path.dirname(HERE); sys.path.insert(0, HERE)
import make_skeleton as mk, motion
BANK = "/Users/abhipro/Developer/Github/blox-office/staging/scripts-bank/ps2_s2_s5_prep"
PY = os.path.expanduser("~/.roblox-shorts-venv/bin/python"); FF = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"
LIB = json.load(open(os.path.expanduser("~/.claude/skills/ps2-story-shorts/library/library.json")))["characters"]
ARCH = ["cop", "businesswoman", "skater_guy", "mom", "old_man", "grandma", "office_guy", "young_woman"]
ROLES = ["LEO", "SAM", "MIA", "RAVI"]
DEFAULT_SETTINGS = {"LEO": [0.4, 0.8, 0.45], "SAM": [0.4, 0.8, 0.4], "MIA": [0.5, 0.8, 0.35], "RAVI": [0.55, 0.75, 0.15]}

def pack_dir(season, ep):
    base = os.path.join(BANK, season)
    return [os.path.join(base, d) for d in os.listdir(base) if d.startswith(ep + "-")][0]

def resolve_cast(season, ep, src):
    m = re.search(r"Cast mapping:\*\*\s*(.+)", open(os.path.join(src, "script.md"), encoding="utf-8").read())
    if m:
        pairs = dict(re.findall(r"(\w+)=([\w_]+)", m.group(1)))
        mapping = {k.upper(): v.strip() for k, v in pairs.items()}
        source = "script"
    else:
        n = int(re.sub(r"\D", "", ep))
        mapping = {r: ARCH[(n * 4 + i) % len(ARCH)] for i, r in enumerate(ROLES)}   # deterministic rotation
        source = "rotation"
    cast = {r: {"kokoro": LIB[mapping[r]]["voice"]["kokoro"], "settings": DEFAULT_SETTINGS[r]} for r in ROLES}
    return mapping, cast, source

def build(season, ep):
    src = pack_dir(season, ep); dst = os.path.join(PILOT, ep); os.makedirs(dst, exist_ok=True)
    zone = json.load(open(os.path.join(src, "beats_stub.json")))["primary_set"]
    mapping, cast, source = resolve_cast(season, ep, src)
    json.dump({"ep": ep, "season": season, "source": source, "cast": mapping}, open(os.path.join(dst, "cast_resolved.json"), "w"), indent=1)
    d = json.load(open(os.path.join(src, "dialogue.json"))); d["cast"] = {r: {"kokoro": c["kokoro"], "settings": c["settings"]} for r, c in cast.items()}
    json.dump(d, open(os.path.join(dst, "dialogue.json"), "w"), indent=1)
    subprocess.run([PY, os.path.expanduser("~/.claude/skills/ps2-story-shorts/scripts/dialogue.py"), "dialogue.json", "--engine", "kokoro"], cwd=dst, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    F = subprocess.run([FF, "-hide_banner", "-i", os.path.join(dst, "vo.wav"), "-af", "loudnorm=I=-16:TP=-2:LRA=11:print_format=json", "-f", "null", "-"], capture_output=True, text=True).stderr
    m = json.loads(F[F.index("{"): F.rindex("}") + 1])
    lf = "loudnorm=I=-16:TP=-2:LRA=11:measured_I=%s:measured_TP=%s:measured_LRA=%s:measured_thresh=%s:offset=%s:linear=true" % (m["input_i"], m["input_tp"], m["input_lra"], m["input_thresh"], m["target_offset"])
    subprocess.run([FF, "-hide_banner", "-loglevel", "error", "-y", "-i", os.path.join(dst, "vo.wav"), "-af", lf, "-ar", "48000", os.path.join(dst, "vo_norm.wav")], check=True)
    tl = json.load(open(os.path.join(dst, "timeline.json"))); shutil.copy(os.path.join(src, "script.md"), os.path.join(dst, "script.md"))
    json.dump([["vo.wav", 0, 1.0]], open(os.path.join(dst, "mix.json"), "w"))
    rows = {r["shot_index"]: r for r in motion.plan_for(src)}; cuts = [s["t0"] for s in tl["shots"][1:]]
    tpl = open(mk.STORY_TEMPLATE, encoding="utf-8").read()
    head, rest = tpl.split("# ================================================================== shots", 1); _, tail = rest.split("# ---- look + checks + render", 1)
    body = head + mk.shot_block(tl) + "\n# ---- look + checks + render" + tail
    old = re.search(r'sets\.cast\(\{[^}]*\}, CLIPS\)', body).group(0)
    names = {"LEO": "Leo", "SAM": "Sam", "MIA": "Mia", "RAVI": "Ravi"}
    newcast = 'sets.cast({' + ", ".join('"%s": "%s"' % (names[r], mapping[r]) for r in ROLES) + '}, CLIPS)'
    body = body.replace(old, newcast)
    anchor = 'sets.lib_prop("water_cooler", (-2.9, 0.4, 0), rot_deg=90)\n'
    body = body.replace(anchor, anchor + 'import sys as _s; _s.path.insert(0, "%s")\nimport zones as _zones\n_zones.apply_zone("%s")\n' % (HERE, zone))
    body = re.sub(r'stage\.single\("s(\d{2})", ("\w+"), size="medium", side=-15\)',
                  lambda mm: f'stage.single("s{int(mm.group(1)):02d}", {mm.group(2)}, size="medium", side=-15, push={0.1 + (motion.push_for(rows[int(mm.group(1))]) if int(mm.group(1)) in rows else 0):.2f})', body)
    whip = "import sys as _s2; _s2.path.insert(0, '%s')\nimport transitions as _tr\n_tr.apply_cut_whip_fov(bpy.context.scene.camera, %r, base_lens=36.0, punch_lens=40.0, window_s=0.16)\n\n" % (os.path.join(PILOT, "_shared"), cuts)
    body = body.replace("# ---- look + checks + render", whip + "# ---- look + checks + render", 1)
    body = body.replace('stage.finish("ep25")', f'stage.finish("{ep}")').replace("Ep25", ep.upper()).replace("EP25", ep.upper())
    open(os.path.join(dst, "story.py"), "w", encoding="utf-8").write(body)
    subprocess.run([PY, os.path.join(PILOT, "_shared", "captions_ass.py"), dst, "--vo", os.path.join(dst, "vo.wav"), "--timeline", os.path.join(dst, "timeline.json"), "--out", os.path.join(dst, "captions_v2.ass")], check=True, capture_output=True)
    return zone, source, mapping

if __name__ == "__main__":
    season = sys.argv[1]
    for ep in sys.argv[2:]:
        try:
            z, s, mp = build(season, ep); print(ep, z, s, json.dumps(mp), flush=True)
        except Exception as ex:
            print(ep, "FAILED", str(ex)[:120], flush=True)
