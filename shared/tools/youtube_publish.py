"""Blox Office YouTube Shorts uploader. DRY-RUN by default. Live upload needs --live --confirm.
Reads the "[YOUTUBE SHORTS]" block (Title:, Description: ... until next [ block) from a social_publish.txt.
Uploads as PRIVATE unless --privacy is given (unverified API projects are forced private anyway).

    python youtube_publish.py <video.mp4> --social-file <social_publish.txt> [--slot-id ID] [--privacy private] [--live --confirm]
Credentials: ~/.config/blox-office/youtube/{client_secret,token}.json (OCI) or shared/tools/youtube_*.json (Mac).
Receipts: <token dir>/yt-receipts.jsonl. A slot with a PUBLISHED receipt is refused.
"""
import argparse, json, os, re, sys, time
CRED_DIRS = [os.path.expanduser("~/.config/blox-office/youtube"), os.path.join(os.path.dirname(os.path.abspath(__file__)))]

def find_cred(name):
    for d in CRED_DIRS:
        for f in (name, f"youtube_{name}" if name == "token.json" else name):
            p = os.path.join(d, f)
            if os.path.isfile(p): return p
    return None

def shorts_block(path):
    lines = open(path, encoding="utf-8").read().splitlines()
    start = next((i for i, l in enumerate(lines) if l.strip() == "[YOUTUBE SHORTS]"), None)
    if start is None: raise SystemExit("no [YOUTUBE SHORTS] block in " + path)
    title, desc, grab = None, [], False
    for l in lines[start + 1:]:
        if l.startswith("[") and l.strip().endswith("]"): break
        if l.startswith("Title:"): title = l.split(":", 1)[1].strip(); continue
        if l.strip() == "Description:": grab = True; continue
        if grab: desc.append(l)
    return title, "\n".join(desc).strip()

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("video"); ap.add_argument("--social-file", required=True); ap.add_argument("--slot-id", default=None)
    ap.add_argument("--privacy", default="private", choices=["private", "unlisted", "public"])
    ap.add_argument("--live", action="store_true"); ap.add_argument("--confirm", action="store_true")
    a = ap.parse_args()
    title, desc = shorts_block(a.social_file)
    problems = []
    if not title: problems.append("no Title")
    if title and len(title) > 100: problems.append("title > 100 chars")
    if len(desc) > 5000: problems.append("description > 5000 chars")
    if not os.path.isfile(a.video): problems.append("video missing")
    size_mb = round(os.path.getsize(a.video) / 1e6, 1) if os.path.isfile(a.video) else 0
    cs, tok = find_cred("client_secret.json"), find_cred("token.json")
    if not cs or not tok: problems.append("client_secret/token not found")
    channel = None
    if not problems:
        from google.oauth2.credentials import Credentials
        from google.auth.transport.requests import Request
        from googleapiclient.discovery import build
        creds = Credentials.from_authorized_user_file(tok, ["https://www.googleapis.com/auth/youtube.upload", "https://www.googleapis.com/auth/youtube.readonly"])
        if not creds.valid: creds.refresh(Request())
        yt = build("youtube", "v3", credentials=creds, cache_discovery=False)
        items = yt.channels().list(part="snippet", mine=True).execute().get("items", [])
        channel = items[0]["snippet"]["title"] if items else None
        if not channel: problems.append("token has no channel")
    receipts = os.path.join(os.path.dirname(tok) if tok else ".", "yt-receipts.jsonl")
    if a.slot_id and os.path.isfile(receipts):
        done = [json.loads(l) for l in open(receipts) if a.slot_id in l and '"PUBLISHED"' in l]
        if done: problems.append(f"slot {a.slot_id} already PUBLISHED")
    report = {"slot_id": a.slot_id, "file": os.path.basename(a.video), "size_mb": size_mb, "title": title,
              "description_chars": len(desc), "privacy": a.privacy, "channel": channel, "problems": problems,
              "mode": "live" if a.live else "dry-run"}
    print(json.dumps(report, indent=2))
    if problems: sys.exit(2)
    if not a.live:
        print("DRY RUN: checks passed. Re-run with --live --confirm to upload."); return
    if not a.confirm: sys.exit("refusing live upload without --confirm")
    from googleapiclient.http import MediaFileUpload
    body = {"snippet": {"title": title, "description": desc, "categoryId": "28"},
            "status": {"privacyStatus": a.privacy, "selfDeclaredMadeForKids": False}}
    media = MediaFileUpload(a.video, mimetype="video/mp4", resumable=True, chunksize=8 * 1024 * 1024)
    req = yt.videos().insert(part="snippet,status", body=body, media_body=media)
    resp = None
    while resp is None:
        _, resp = req.next_chunk()
    rec = {"ts": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), "slot_id": a.slot_id, "video_id": resp["id"],
           "state": "PUBLISHED", "privacy": a.privacy, "file": os.path.basename(a.video)}
    open(receipts, "a").write(json.dumps(rec) + "\n")
    print("PUBLISHED", resp["id"], "https://youtube.com/shorts/" + resp["id"])

if __name__ == "__main__":
    main()
