#!/usr/bin/env python3
"""Convert legacy S4 dialogue.json files (without a 'shots' key) into the standard shot-based schema.

Standard shape:
    {
        "title": ...,
        "needs_new_premise": ...,
        "cast": {...},
        "shots": [
            {"name": "s01", "lines": [{"who": "...", "text": "...", "pre": 0.0}, ...], "after": 0.25, "lead": 0.0}
        ]
    }

Reads spoken lines from script.md when dialogue.json contains placeholder text or lacks 'shots'.
"""
import argparse
import glob
import json
import os
import re
import sys

DEFAULT_CAST = {
    "LEO": {"elevenlabs": "pNInz6obpgDQGcFmaJgB", "kokoro": "am_adam", "settings": [0.4, 0.8, 0.45]},
    "SAM": {"elevenlabs": "TX3LPaxmHKxFdv7VOQHJ", "kokoro": "am_puck", "settings": [0.4, 0.8, 0.4]},
    "MIA": {"elevenlabs": "hpp4J3VqNfWAUOO0d1Us", "kokoro": "af_bella", "settings": [0.5, 0.8, 0.35]},
    "RAVI": {"elevenlabs": "bIHbv24MWmeRgasZH58o", "kokoro": "am_michael", "settings": [0.55, 0.75, 0.15]},
}

LINE_RE = re.compile(r"^\s*\d+\.\s+\*\*([A-Z]+):\*\*\s*(.+?)\s*$")


def parse_script_lines(script_path):
    lines = []
    if not os.path.exists(script_path):
        return lines
    with open(script_path, encoding="utf-8") as f:
        for raw in f:
            m = LINE_RE.match(raw)
            if m:
                lines.append({"who": m.group(1), "text": m.group(2), "pre": 0.0})
    return lines


def adapt_pack(pack_dir, write=False):
    dj_path = os.path.join(pack_dir, "dialogue.json")
    sm_path = os.path.join(pack_dir, "script.md")
    pack_name = os.path.basename(pack_dir.rstrip("/"))

    with open(dj_path, encoding="utf-8") as f:
        dj = json.load(f)

    script_lines = parse_script_lines(sm_path)
    if "shots" in dj:
        after_count = sum(len(s.get("lines", [])) for s in dj["shots"])
        return {
            "pack": pack_name,
            "status": "already_standard",
            "script_lines": len(script_lines),
            "converted_lines": after_count,
            "match": after_count == len(script_lines),
        }

    # Group spoken lines into 8 shots (2 lines per shot when 16 lines, balanced otherwise)
    src_lines = script_lines
    if not src_lines:
        src_lines = [
            {"who": item.get("speaker", "SAM"), "text": item.get("text", ""), "pre": 0.0}
            for item in dj.get("lines", [])
        ]

    n_shots = 8 if len(src_lines) >= 8 else max(1, len(src_lines))
    shots = []
    q, r = divmod(len(src_lines), n_shots)
    idx = 0
    for i in range(n_shots):
        take = q + (1 if i < r else 0)
        chunk = src_lines[idx : idx + take]
        idx += take
        shots.append({
            "name": f"s{i+1:02d}",
            "lines": chunk,
            "after": 0.25,
            "lead": 0.0,
        })

    out = {
        "title": pack_name,
        "needs_new_premise": "needs-new-premise" in pack_name,
        "cast": dj.get("cast", DEFAULT_CAST),
        "shots": shots,
    }

    if write:
        with open(dj_path, "w", encoding="utf-8") as f:
            json.dump(out, f, indent=2, ensure_ascii=False)
            f.write("\n")

    after_count = sum(len(s["lines"]) for s in out["shots"])
    return {
        "pack": pack_name,
        "status": "converted" if write else "would_convert",
        "script_lines": len(script_lines),
        "converted_lines": after_count,
        "match": after_count == len(script_lines),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("paths", nargs="*", help="Pack directories to adapt (default: all S4 ps2_reels)")
    ap.add_argument("--write", action="store_true", help="Write converted dialogue.json in place")
    ap.add_argument("--report", help="Write markdown report to path")
    args = ap.parse_args()

    if args.paths:
        packs = args.paths
    else:
        packs = []
        for d in sorted(glob.glob("staging/scripts-bank/ps2_s2_s5_prep/s4/ep*")):
            bs = os.path.join(d, "beats_stub.json")
            if os.path.exists(bs) and json.load(open(bs)).get("backend") == "ps2_reels":
                packs.append(d)

    results = [adapt_pack(p, write=args.write) for p in packs]
    mismatches = [r for r in results if not r["match"]]

    lines = [
        "# S4 `ps2_reels` Dialogue Adapter Report",
        "",
        f"- Packs checked: **{len(results)}**",
        f"- Converted: **{sum(1 for r in results if r['status'] == 'converted')}**",
        f"- Already standard: **{sum(1 for r in results if r['status'] == 'already_standard')}**",
        f"- Line-count matches (`converted == script.md`): **{len(results) - len(mismatches)}/{len(results)}**",
        "",
        "| Pack | Status | `script.md` Lines | `dialogue.json` Lines | Match |",
        "|---|---|---:|---:|:---:|",
    ]
    for r in results:
        lines.append(
            f"| `{r['pack']}` | {r['status']} | {r['script_lines']} | {r['converted_lines']} | {'YES' if r['match'] else 'NO'} |"
        )
    report_text = "\n".join(lines) + "\n"

    if args.report:
        with open(args.report, "w", encoding="utf-8") as f:
            f.write(report_text)
    print(report_text)
    return 1 if mismatches else 0


if __name__ == "__main__":
    sys.exit(main())
