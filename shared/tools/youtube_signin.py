"""One-time YouTube sign-in for the Blox Office uploader. Opens a browser; approve the channel owner's account.
Writes shared/tools/youtube_token.json (gitignored) and prints the channel the token belongs to.
    ~/.roblox-shorts-venv/bin/python shared/tools/youtube_signin.py [--client shared/tools/youtube_client_secret.json]
"""
import argparse, json, os
from google_auth_oauthlib.flow import InstalledAppFlow
from googleapiclient.discovery import build

SCOPES = ["https://www.googleapis.com/auth/youtube.upload", "https://www.googleapis.com/auth/youtube.readonly", "https://www.googleapis.com/auth/youtube"]
HERE = os.path.dirname(os.path.abspath(__file__))

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--client", default=os.path.join(HERE, "youtube_client_secret.json"))
    ap.add_argument("--token-out", default=os.path.join(HERE, "youtube_token.json"))
    a = ap.parse_args()
    flow = InstalledAppFlow.from_client_secrets_file(a.client, SCOPES)
    creds = flow.run_local_server(port=0, prompt="consent", access_type="offline")
    with open(a.token_out, "w") as f:
        f.write(creds.to_json())
    os.chmod(a.token_out, 0o600)
    yt = build("youtube", "v3", credentials=creds, cache_discovery=False)
    resp = yt.channels().list(part="snippet", mine=True).execute()
    items = resp.get("items", [])
    if items:
        print("SIGNED_IN channel:", items[0]["snippet"]["title"], items[0]["id"])
    else:
        print("SIGNED_IN but no channel found for this account")

if __name__ == "__main__":
    main()
