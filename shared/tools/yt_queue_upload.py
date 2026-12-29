"""Upload the Blox Office YouTube queue as PRIVATE. Resumable: items already uploaded are skipped.
Runs on OCI with ~/.config/blox-office/youtube/{client_secret,token}.json and ~/yt_queue/{queue.json,files/}.
    ~/yt-venv/bin/python yt_queue_upload.py [--limit N] [--dry-run]
Logs to ~/yt_queue/logs/upload.log. Stops at the daily quota (default 90 uploads) and on any auth error.
"""
import argparse, datetime, json, os, sys, time
from google.oauth2.credentials import Credentials
from google.auth.transport.requests import Request
from googleapiclient.discovery import build
from googleapiclient.http import MediaFileUpload
from googleapiclient.errors import HttpError
Q = os.path.expanduser("~/yt_queue/queue.json"); FILES = os.path.expanduser("~/yt_queue/files")
LOG = os.path.expanduser("~/yt_queue/logs/upload.log")
CRED = os.path.expanduser("~/.config/blox-office/youtube")
SCOPES = ["https://www.googleapis.com/auth/youtube", "https://www.googleapis.com/auth/youtube.upload"]

def log(msg):
    os.makedirs(os.path.dirname(LOG), exist_ok=True)
    line = f"{datetime.datetime.utcnow().isoformat(timespec='seconds')}Z {msg}"
    print(line, flush=True); open(LOG, "a").write(line + "\n")

def save(queue):
    tmp = Q + ".tmp"; json.dump(queue, open(tmp, "w"), indent=1, ensure_ascii=False); os.replace(tmp, Q)

def main():
    ap = argparse.ArgumentParser(); ap.add_argument("--limit", type=int, default=90); ap.add_argument("--dry-run", action="store_true")
    a = ap.parse_args()
    queue = json.load(open(Q))
    todo = [i for i in queue if i.get("status") in (None, "pending")]
    log(f"start: {len(todo)} pending of {len(queue)}; limit {a.limit}; dry_run={a.dry_run}")
    creds = Credentials.from_authorized_user_file(os.path.join(CRED, "token.json"), SCOPES)
    if not creds.valid: creds.refresh(Request())
    yt = build("youtube", "v3", credentials=creds, cache_discovery=False)
    done = 0
    for item in todo:
        if done >= a.limit: log("daily limit reached, stopping"); break
        path = os.path.join(FILES, item["ep"] + ".mp4")
        if not os.path.isfile(path) or os.path.getsize(path) == 0:
            item["status"] = "missing_file"; save(queue); log(f"{item['ep']} SKIP missing file"); continue
        if a.dry_run:
            log(f"{item['ep']} DRY would upload private: {item['title']!r} ({os.path.getsize(path)//1000000} MB)"); done += 1; continue
        body = {"snippet": {"title": item["title"][:100], "description": item["description"][:5000], "categoryId": "24"},
                "status": {"privacyStatus": "private", "selfDeclaredMadeForKids": False}}
        try:
            media = MediaFileUpload(path, mimetype="video/mp4", resumable=True, chunksize=8 * 1024 * 1024)
            req = yt.videos().insert(part="snippet,status", body=body, media_body=media)
            resp = None
            while resp is None:
                _, resp = req.next_chunk()
            item.update(status="uploaded", video_id=resp["id"], uploaded_at=datetime.datetime.utcnow().isoformat(timespec="seconds"))
            save(queue); done += 1
            log(f"{item['ep']} UPLOADED private video_id={resp['id']} title={item['title']!r}")
        except HttpError as e:
            code = e.status_code
            log(f"{item['ep']} FAILED http={code} {str(e.content)[:200]}")
            if code in (401, 403) and b"quota" in e.content.lower(): log("quota exceeded, stopping"); break
            if code in (401, 403): log("auth/permission error, stopping"); break
            item["status"] = "failed"; save(queue)
        time.sleep(5)
    log(f"end: uploaded/checked this run = {done}")

if __name__ == "__main__":
    main()
