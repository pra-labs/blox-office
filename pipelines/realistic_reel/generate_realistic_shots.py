#!/usr/bin/env python3
"""Character-locked shot prompt registry for realistic vertical Reels (1080x1920).

Parses dialogue.json and source_meta.json from a pack directory and writes a
deterministic shot manifest JSON pairing locked character sheets (SAM, LEO, MIA, RAVI)
with explicit physical environments and props (oat milk cartons, laptops, mugs, lanyards).
"""
import argparse
import json
import os

CHARACTER_SHEETS = {
    "RAVI": "South Asian man late-20s, dark charcoal hoodie, blue lanyard badge",
    "MIA": "East Asian woman late-20s, sage green knit cardigan over white tee, blue lanyard badge",
    "LEO": "Caucasian man late-20s, navy polo shirt, thin-rimmed glasses, blue lanyard badge",
    "SAM": "South Asian man early-30s, olive overshirt, short beard, blue lanyard badge",
}
CHARACTER_BIBLE = CHARACTER_SHEETS

ENV_PROPS = {
    "pantry_cooler": "modern sunlit tech office pantry kitchen, stainless steel fridge, oat milk cartons, espresso machine, ceramic coffee mugs",
    "dev_floor": "modern startup open-plan dev floor at dusk, dual monitors, MacBook Pro, mechanical keyboard, iced coffee cup, sticky notes",
    "conference_room": "glass-walled tech office conference room, oak table, whiteboard, laptops, ceramic coffee mugs",
    "server_room": "cool-lit server room aisle, glowing rack LEDs, coiled patch cables, rugged laptop on cart",
}


def build_shot_manifest(pack_dir, out_json=None, max_shots=2):
    sm_path = os.path.join(pack_dir, "source_meta.json")
    bs_path = os.path.join(pack_dir, "beats_stub.json")
    dj_path = os.path.join(pack_dir, "dialogue.json")

    title = os.path.basename(pack_dir.rstrip("/"))
    if os.path.exists(sm_path):
        title = json.load(open(sm_path, encoding="utf-8")).get("title") or title
    primary_set = "dev_floor"
    if os.path.exists(bs_path):
        primary_set = json.load(open(bs_path, encoding="utf-8")).get("primary_set", primary_set)
    dj = json.load(open(dj_path, encoding="utf-8"))

    env = ENV_PROPS.get(primary_set, ENV_PROPS["dev_floor"])
    shots = []
    for idx, sh in enumerate(dj.get("shots", [])[:max_shots], start=1):
        lines = sh.get("lines", [])
        who = lines[0].get("who", "SAM") if lines else "SAM"
        char_desc = CHARACTER_SHEETS.get(who, CHARACTER_SHEETS["SAM"])
        line_txt = lines[0].get("text", "") if lines else title
        shots.append({
            "shot": f"s{idx:02d}",
            "speaker": who,
            "line": line_txt,
            "environment": primary_set,
            "prompt": (
                f"Photorealistic 9:16 vertical DSLR photograph (1080x1920), candid filmic lighting, "
                f"shallow depth of field. Environment: {env}. Subject: {char_desc}. "
                f"Action/beat: {line_txt}. NO text overlays, NO watermarks."
            ),
        })

    manifest = {"pack": os.path.basename(pack_dir.rstrip("/")), "title": title, "primary_set": primary_set, "shots": shots}
    if out_json:
        os.makedirs(os.path.dirname(out_json), exist_ok=True)
        with open(out_json, "w", encoding="utf-8") as f:
            json.dump(manifest, f, indent=2, ensure_ascii=False)
            f.write("\n")
    return manifest


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pack_dir")
    ap.add_argument("--out", required=True)
    ap.add_argument("--max-shots", type=int, default=2)
    args = ap.parse_args()
    m = build_shot_manifest(args.pack_dir, args.out, args.max_shots)
    print(json.dumps({"pack": m["pack"], "shots": len(m["shots"]), "out": args.out}))


if __name__ == "__main__":
    main()
