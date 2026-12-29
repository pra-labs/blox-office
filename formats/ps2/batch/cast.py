"""PS2 cast resolver: core anchors plus at most one guest cameo per episode.

Rule
----
1. Four core anchors speak every PS2 S2 episode, as declared by each script's
   "Cast mapping" line: LEO=boss, SAM=office_guy, MIA=young_woman, RAVI=jersey_guy.
   Their character keys, Kokoro voices, ElevenLabs IDs and voice settings come from
   cast_map.json and the library (~/.claude/skills/ps2-story-shorts/library/library.json).
2. Guest rule (conservative): scan the dialogue in order and find the FIRST line
   whose text matches a trigger pattern in cast_map.json ("guest_triggers").
   That single line is re-assigned to the speaker key "GUEST", played by the
   trigger's library character. At most one guest per episode (max_guests_per_episode).
   The anchors are left unchanged when no trigger fires.
3. A trigger is skipped if its character or Kokoro voice is already used by an
   anchor, so a guest never doubles a core voice (e.g. young_woman is Mia's).
4. apply_guest_roles() returns a copy of the dialogue with the guest line marked
   (dialogue["guest"] = {...}); resolve_cast() reads that marker and adds the GUEST
   entry to the cast. Call apply_guest_roles first, then resolve_cast.

Outputs
-------
- resolve_cast(pack_id, dialogue) -> (cast, sets_cast)
    cast:      {speaker: {"archetype", "kokoro", "settings": [st, sim, style], "elevenlabs"?}}
               (the shape dialogue.py reads)
    sets_cast: {speaker: library character key}  (the mapping for sets.cast in the Blender story)
- apply_guest_roles(dialogue) -> (dialogue_copy, guest_info_or_None)

Dialogue shape: the dialogue.json shape, {"shots": [{"lines": [{"who", "text"}]}]}.

Dry run (prints only, never calls dialogue.py or renders):
    python3 cast.py <episode-dir> [<episode-dir> ...]
"""
import copy
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
MAP_PATH = os.path.join(HERE, "cast_map.json")
LIB_DEFAULT = os.path.expanduser("~/.claude/skills/ps2-story-shorts/library/library.json")


def _load_map():
    with open(MAP_PATH) as f:
        return json.load(f)


def _library(cfg):
    path = os.path.expanduser(cfg.get("library", LIB_DEFAULT))
    with open(path) as f:
        return json.load(f)["characters"]


def _char_entry(lib, key):
    if key not in lib:
        raise KeyError(f"library character {key!r} not found")
    v = lib[key].get("voice", {})
    out = {"archetype": key, "kokoro": v["kokoro"]}
    if v.get("elevenlabs"):
        out["elevenlabs"] = v["elevenlabs"]
    return out


def _anchor_voices(cfg, lib):
    used_chars = {a["character"] for a in cfg["anchors"].values()}
    used_voices = {lib[c]["voice"]["kokoro"] for c in used_chars}
    return used_chars, used_voices


def _iter_lines(dialogue):
    for shot in dialogue.get("shots", []):
        for line in shot.get("lines", []):
            yield line


def apply_guest_roles(dialogue):
    """Return (copy, guest_info). guest_info is None when no trigger fires (anchors unchanged)."""
    cfg = _load_map()
    lib = _library(cfg)
    out = copy.deepcopy(dialogue)
    out.pop("guest", None)
    used_chars, used_voices = _anchor_voices(cfg, lib)
    cap = cfg.get("max_guests_per_episode", 1)
    if cap < 1:
        return out, None
    guest_speaker = cfg.get("guest_speaker", "GUEST")
    for trig_name, spec in cfg["guest_triggers"].items():
        char = spec["character"]
        if char in used_chars or lib[char]["voice"]["kokoro"] in used_voices:
            continue  # never double a core voice
        pat = re.compile(spec["pattern"], re.IGNORECASE)
        for shot_i, shot in enumerate(out.get("shots", [])):
            for line_i, line in enumerate(shot.get("lines", [])):
                if pat.search(line.get("text", "")):
                    line["who"] = guest_speaker
                    info = {"trigger": trig_name, "character": char,
                            "shot": shot_i, "line": line_i, "text": line["text"]}
                    out["guest"] = info
                    return out, info
    return out, None


def resolve_cast(pack_id, dialogue):
    """Return (cast, sets_cast) for the dialogue. Call apply_guest_roles first to get the GUEST line."""
    cfg = _load_map()
    lib = _library(cfg)
    cast, sets_cast = {}, {}
    for speaker, a in cfg["anchors"].items():
        entry = _char_entry(lib, a["character"])
        entry["settings"] = a["settings"]
        cast[speaker] = entry
        sets_cast[speaker] = a["character"]
    speakers = {l.get("who") for l in _iter_lines(dialogue)}
    unknown = speakers - set(cast) - {cfg.get("guest_speaker", "GUEST")}
    if unknown:
        raise ValueError(f"[{pack_id}] speakers with no anchor or guest entry: {sorted(unknown)}")
    g = dialogue.get("guest")
    if g:
        entry = _char_entry(lib, g["character"])
        entry["settings"] = cfg.get("guest_settings", [0.5, 0.8, 0.35])
        speaker = cfg.get("guest_speaker", "GUEST")
        cast[speaker] = entry
        sets_cast[speaker] = g["character"]
    return cast, sets_cast


def _dry_run(folder):
    pack_id = os.path.basename(os.path.normpath(folder))
    with open(os.path.join(folder, "dialogue.json")) as f:
        dialogue = json.load(f)
    d2, guest = apply_guest_roles(dialogue)
    cast, sets_cast = resolve_cast(pack_id, d2)
    print(f"== {pack_id}")
    for sp, e in cast.items():
        print(f"  {sp:5s} {e['archetype']:13s} kokoro={e['kokoro']:10s} "
              f"settings={e['settings']} elevenlabs={'yes' if 'elevenlabs' in e else 'no'}")
    print(f"  sets.cast: {sets_cast}")
    if guest:
        print(f"  guest: trigger={guest['trigger']} -> {guest['character']} "
              f"(shot {guest['shot']}, line {guest['line']}): {guest['text']!r}")
    else:
        print("  guest: none (anchors only)")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(0)
    for p in sys.argv[1:]:
        _dry_run(p)
