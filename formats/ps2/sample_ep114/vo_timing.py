"""Word-level vo_timing.json with the same alignment the captions use."""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(HERE, "../../../pipelines/blender/ps2_pilot/_shared"))
import captions_ass as C
heard = C.whisper_words(os.path.join(HERE, "vo.wav"))
out = []
for shot in json.load(open(os.path.join(HERE, "timeline.json")))["shots"]:
    for l in shot["lines"]:
        ww = C.line_words(l["text"], l["t"], l["t"] + l["d"], heard)
        out.append({"shot": shot["name"], "who": l["who"], "text": l["text"], "words": [[w, round(s, 2), round(e, 2)] for w, (s, e) in ww]})
json.dump(out, open(os.path.join(HERE, "vo_timing.json"), "w"), indent=1)
