# Instagram Reels API setup

Publisher: `shared/tools/ig_publish.py`. Config template: `shared/tools/ig.env.example`.
Dry-run is the default. Live posting needs `--live --confirm`.

## 1. Accounts and Meta app (one-time, manual)
Your app uses **Instagram API with Unified Login** (config ID `1236778045508937`).
"API setup with Instagram login" is not available for new apps, so do not use that path.

1. Switch the Instagram account to **Professional** (Creator or Business).
2. Create the app at https://developers.facebook.com/apps/ (type: Business). Add the **Instagram API** use case.
3. Under **Roles**, add the Instagram account as an **Instagram Tester** and accept the invite in the Instagram app.
4. Under **2. Generate access tokens**, add the Instagram account. Use a **Business Integration System User** token (host `graph.facebook.com`).
5. Permissions needed: `instagram_basic`, `instagram_content_publish`. Development mode covers accounts with a tester role; live use by others needs App Review.
6. Get the IG professional account ID for `IG_USER_ID` from the token-generation screen, or `GET /me/accounts` then `GET /{page-id}?fields=instagram_business_account`.

Notes from Meta's Content Publishing guide:
- Host is `graph.facebook.com` (uploads use `rupload.facebook.com`). The publisher already uses this host.
- Reels: `media_type=REELS`, `video_url` must be publicly reachable at the time of the call.
- Quota: `content_publishing_limit` is the source of truth. Meta's pages quote both 50 and 100 posts per 24 h.
- Publishing a Page-linked account that needs Page Publishing Authorization fails until PPA is done.

## 2. Local config
```bash
cp shared/tools/ig.env.example shared/tools/ig.env   # gitignored; fill in
chmod 600 shared/tools/ig.env
```

## 3. Media hosting
The Graph API pulls the video from a public HTTPS URL, so it cannot take a local file.
Host the final mp4s in a public bucket or CDN (e.g. Cloudflare R2 public bucket, free tier).
`MEDIA_STAGING_BASE_URL` is the folder URL; the publisher uses `<base>/<filename>`.
Upload only finished `epNN_final.mp4` files. Do not upload anything containing personal details.

## 4. Use
```bash
set -a; source shared/tools/ig.env; set +a
# Dry run (safe; checks codec, duration, caption, staged URL, duplicate slot)
python3 shared/tools/ig_publish.py episodes/sdet_reels/ep20-jwt-never-expires/ep20_final.mp4 \
  --slot-id ep20-jwt-never-expires --caption-file episodes/sdet_reels/ep20-jwt-never-expires/caption.txt
# Live (posts for real)
python3 shared/tools/ig_publish.py <same args> --live --confirm
```

Receipts are appended to `publish/publish-receipts.jsonl` (gitignored). A slot already marked
`PUBLISHED` or `UNKNOWN` is refused.

## Limits and gotchas
- Reel: MP4/MOV, H.264 + AAC, 9:16, 3–90 s, faststart. Caption max 2,200 characters.
- API-published posts are capped per rolling 24 h (`content_publishing_limit`).
- `UNKNOWN` means a publish call timed out. Check `GET /{ig-user-id}/media` before retrying.
- Target account: `@cheifbugofficer` (renamed from `@sherubhai.qa`). The numeric `IG_USER_ID` is unchanged by the rename. Nothing is posted until you run with `--live --confirm`
  and approve the target account.
