"""PS2 finish with lower-third ASS captions and -16 LUFS / -2 dBTP audio.

Pipeline (ps2-story-shorts frames -> MP4, without its top pixel captions):
  1. ps2_finish.py: frames -> video, music + VO (mix.json) + SFX cues (mix_plan.json, shared/sfx), NO built-in captions.
  2. two-pass loudnorm to -16 LUFS / -2 dBTP, audio remuxed with the video untouched.
  3. captions_v2.ass burned in with ffmpeg-full (re-encodes video, CRF 18).
  4. ffprobe + ebur128 print, 9-tile QA strip, frames/ removed.

    python finish_ps2.py <project_dir> <final_name.mp4> --music <mp3> --size 1080x1920 [--font ...]
"""
import argparse, glob, json, os, shutil, subprocess

FF = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"
FP = "/opt/homebrew/opt/ffmpeg-full/bin/ffprobe"
SKILL = os.path.expanduser("~/.claude/skills/ps2-story-shorts/scripts")
HERE = os.path.dirname(os.path.abspath(__file__))


REPO = os.path.abspath(os.path.join(HERE, "../../.."))
BANK = os.path.join(REPO, "staging", "scripts-bank")


def mix_with_sfx(P):
    """mix.json entries plus the mix_plan.json SFX cues, as [file, start_s, linear_volume].

    The plan is the project's own, else the episode's pack. A cue tagged with a shot name ("s03") starts
    at that shot in timeline.json, because pack timestamps predate the recorded VO.
    """
    mix = json.load(open(os.path.join(P, "mix.json")))
    ep = os.path.basename(P)
    plans = [os.path.join(P, "mix_plan.json")]
    for pat in (f"{BANK}/*/{ep}-*/mix_plan.json", f"{BANK}/*/*/{ep}-*/mix_plan.json",
                f"{REPO}/staging/packs/{ep}-*/audio/mix_plan.json"):
        plans += sorted(glob.glob(pat))
    cues = []
    for plan in plans:
        if os.path.exists(plan):
            cues = [c for c in json.load(open(plan)).get("cues", []) if isinstance(c, dict) and c.get("sfx_id")] \
                if open(plan).read(1) == "{" else []
            if cues:
                break
    if not cues:
        print("SFX: no cues for", ep)
        return mix
    tl = os.path.join(P, "timeline.json")
    starts = {s["name"]: s["t0"] for s in json.load(open(tl))["shots"]} if os.path.exists(tl) else {}
    for c in cues:
        wav = os.path.join(REPO, "shared", "sfx", c["sfx_id"] + ".wav")
        if not os.path.exists(wav):
            raise SystemExit(f"missing SFX {wav} (see shared/sfx/synth_ps2_sfx.sh)")
        mix.append([wav, starts.get(c.get("beat"), c.get("timestamp_sec", 0)), round(10 ** (c.get("gain_db", -8) / 20), 3)])
    print(f"SFX: {len(cues)} cues from {os.path.relpath(plan, REPO)}")
    return mix


def run(cmd):
    print("$", " ".join(cmd)[:200])
    subprocess.run(cmd, check=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("project"); ap.add_argument("name")
    ap.add_argument("--music", required=True); ap.add_argument("--music-volume", default="0.28")
    ap.add_argument("--size", default="1080x1920")
    ap.add_argument("--font", default="/System/Library/Fonts/Supplemental/Arial Bold.ttf")
    ap.add_argument("--frames", default="out")
    a = ap.parse_args()
    P = os.path.abspath(a.project)
    frames = os.path.join(P, a.frames)
    raw = os.path.join(P, "_raw_nocaps.mp4")
    full_mix = os.path.join(P, "_mix_full.json")
    with open(full_mix, "w") as f:
        json.dump(mix_with_sfx(P), f)
    run(["python3", os.path.join(SKILL, "ps2_finish.py"), frames, raw, "--size", a.size,
         "--music", a.music, "--music-volume", a.music_volume, "--sfx", full_mix,
         "--font", a.font])
    # 2. loudnorm (two-pass)
    aud = os.path.join(P, "_aud.wav"); naud = os.path.join(P, "_aud_norm.m4a")
    run([FF, "-hide_banner", "-loglevel", "error", "-y", "-i", raw, "-vn", "-ac", "2", "-ar", "48000", aud])
    j = subprocess.run([FF, "-hide_banner", "-i", aud, "-af", "loudnorm=I=-16:TP=-2:LRA=11:print_format=json", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    m = json.loads(j[j.index("{"): j.rindex("}") + 1])
    lf = (f"loudnorm=I=-16:TP=-2:LRA=11:measured_I={m['input_i']}:measured_TP={m['input_tp']}:"
          f"measured_LRA={m['input_lra']}:measured_thresh={m['input_thresh']}:offset={m['target_offset']}:linear=true")
    run([FF, "-hide_banner", "-loglevel", "error", "-y", "-i", aud, "-af", lf, "-ar", "48000",
         "-c:a", "aac", "-b:a", "192k", naud])
    # 3. lower-third captions burned in (ffmpeg-full has the ass filter)
    ass = os.path.join(P, "captions_v2.ass")
    final = os.path.join(P, a.name)
    run([FF, "-hide_banner", "-loglevel", "error", "-y", "-i", raw, "-i", naud, "-map", "0:v", "-map", "1:a",
         "-vf", f"ass={ass}", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", "-preset", "medium",
         "-c:a", "copy", "-movflags", "+faststart", final])
    for tmp in (raw, aud, naud, full_mix):
        os.remove(tmp)
    # 4. checks
    print(subprocess.run([FP, "-v", "error", "-show_entries", "stream=codec_type,width,height,r_frame_rate,nb_frames",
                          "-show_entries", "format=duration", "-of", "compact", final], capture_output=True, text=True).stdout)
    eb = subprocess.run([FF, "-hide_banner", "-i", final, "-af", "ebur128=peak=true", "-f", "null", "-"],
                        capture_output=True, text=True).stderr
    print("\n".join([l for l in eb.splitlines() if l.strip().startswith(("I:", "Peak:"))][-2:]))
    strip = os.path.join(P, os.path.splitext(a.name)[0] + "_qa_strip.png")
    run([FF, "-hide_banner", "-loglevel", "error", "-y", "-i", final, "-vf",
         "select='not(mod(n\\,90))',scale=216:384,tile=9x1", "-frames:v", "1", strip])
    for f in glob.glob(os.path.join(frames, "f_*.png")):   # frames only; the .blend and stills stay
        os.remove(f)
    print("FINAL", final, "QA", strip)


if __name__ == "__main__":
    main()
