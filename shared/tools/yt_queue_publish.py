"""Make ONE uploaded queue item public per run (cron every 30 min). Only items with status "uploaded" are eligible.
    ~/yt-venv/bin/python yt_queue_publish.py [--dry-run]
Logs to ~/yt_queue/logs/publish.log. Oldest upload goes public first.
"""
import argparse, datetime, json, os
from google.oauth2.credentials import Credentials
from google.auth.transport.requests import Request
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError
Q = os.path.expanduser("~/yt_queue/queue.json"); LOG = os.path.expanduser("~/yt_queue/logs/publish.log")
CRED = os.path.expanduser("~/.config/blox-office/youtube")
SCOPES = ["https://www.googleapis.com/auth/youtube", "https://www.googleapis.com/auth/youtube.upload"]

def log(msg):
    os.makedirs(os.path.dirname(LOG), exist_ok=True)
    line = f"{datetime.datetime.utcnow().isoformat(timespec='seconds')}Z {msg}"
    print(line, flush=True); open(LOG, "a").write(line + "\n")

def main():
    ap = argparse.ArgumentParser(); ap.add_argument("--dry-run", action="store_true"); a = ap.parse_args()
    queue = json.load(open(Q))
    cands = sorted([i for i in queue if i.get("status") == "uploaded" and i.get("video_id")], key=lambda i: i.get("uploaded_at", ""))
    if not cands: log("nothing to publish"); return
    item = cands[0]
    creds = Credentials.from_authorized_user_file(os.path.join(CRED, "token.json"), SCOPES)
    if not creds.valid: creds.refresh(Request())
    yt = build("youtube", "v3", credentials=creds, cache_discovery=False)
    if a.dry_run:
        log(f"{item['ep']} DRY would set public video_id={item['video_id']}"); return
    try:
        yt.videos().update(part="status", body={"id": item["video_id"], "status": {"privacyStatus": "public", "selfDeclaredMadeForKids": False}}).execute()
        item["status"] = "public"; item["public_at"] = datetime.datetime.utcnow().isoformat(timespec="seconds")
        tmp = Q + ".tmp"; json.dump(queue, open(tmp, "w"), indent=1, ensure_ascii=False); os.replace(tmp, Q)
        log(f"{item['ep']} PUBLIC video_id={item['video_id']} https://youtube.com/shorts/{item['video_id']}")
    except HttpError as e:
        log(f"{item['ep']} PUBLISH_FAILED http={e.status_code} {str(e.content)[:200]}")

if __name__ == "__main__":
    main()
