"""Build the ep114 sample with the season builder, then move it here. Run once from anywhere."""
import json, os, shutil, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "../../.."))
PILOT = os.path.join(ROOT, "pipelines/blender/ps2_pilot"); sys.path.insert(0, os.path.join(PILOT, "batch"))
sys.dont_write_bytecode = True
import build_season as B
CAST = {"LEO": "boss", "SAM": "office_guy", "MIA": "businesswoman", "RAVI": "skater_guy"}   # from the request
B.resolve_cast = lambda season, ep, src: (CAST, {r: {"kokoro": B.LIB[CAST[r]]["voice"]["kokoro"], "settings": B.DEFAULT_SETTINGS[r]} for r in B.ROLES}, "request")
_real = B.pack_dir
PACK = os.path.join(HERE, "pack")   # local copy with tighter pauses, so the cut runs 25-30 s
shutil.copytree(_real("s2", "ep114"), PACK, dirs_exist_ok=True)
_d = json.load(open(os.path.join(PACK, "dialogue.json")))
for _sh in _d["shots"]:
    _sh["after"] = 0.85
_d["shots"][0]["lead"] = 0.3
json.dump(_d, open(os.path.join(PACK, "dialogue.json"), "w"), indent=1)
B.pack_dir = lambda season, ep: PACK
print(B.build("s2", "ep114"))
tmp = os.path.join(PILOT, "ep114")
for f in os.listdir(tmp):
    shutil.move(os.path.join(tmp, f), os.path.join(HERE, f))
os.rmdir(tmp)

s = open(os.path.join(HERE, "story.py")).read()
s = s.replace('SHARED = os.path.join(HERE, "..", "_shared")', 'SHARED = "%s/_shared"' % PILOT)
s = s.replace("# ---- look + checks + render", open(os.path.join(HERE, "dots.py")).read() + "\n# ---- look + checks + render", 1)
open(os.path.join(HERE, "story.py"), "w").write(s)

# SFX from the pack's mix_plan, re-timed to the real shot starts
pack = B.pack_dir("s2", "ep114")
shots = {x["name"]: x["t0"] for x in json.load(open(os.path.join(HERE, "timeline.json")))["shots"]}
sfx = os.path.join(ROOT, "staging/packs/ep50-the-458-calendar-invite/audio/sfx")
mix = [["vo.wav", 0, 1.0]] + [[os.path.join(sfx, c["sfx_id"] + ".wav"), shots[c["beat"]], round(10 ** (c["gain_db"] / 20), 3)]
                             for c in json.load(open(os.path.join(pack, "mix_plan.json")))["cues"]]
json.dump(mix, open(os.path.join(HERE, "mix.json"), "w"), indent=1)
json.dump(mix, open(os.path.join(HERE, "mix_plan.json"), "w"), indent=1)
