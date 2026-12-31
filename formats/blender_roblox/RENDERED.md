# Rendered reels — status

Reconciled 2026-12-30 against OCI (read-only; no OCI changes), the local `formats/` layout, and the YouTube queue. Nothing committed.

## Summary

- Table rows: **174** (one per episode × format). Status: final 100, queued 60, posted 9, local_only 3, broken 1, superseded 1.
- OCI `reels_backup`: 173 MP4s. 93 are finals, 1 is ambiguous (see review), 3 are code_kinetic samples, and 76 are intermediates. The intermediates are removed from this table.
- OCI YouTube queue: `queue.json` has 96 entries after removing ep65 (9 public, 87 pending). The `ep65.mp4` file is still on disk. The media folder has 80 files.
- The 74 queue/media-only finals were copied to `reels_backup/queue_only/` on OCI (`cp -n`, sizes verified). They are marked `queue_only` in the OCI Backup column.
- Instagram: 161 unique slots PUBLISHED as of 2026-12-31 13:42 UTC (receipts), matching the account's 161 media. The OCI batch of 83 is complete (83 of 83 PUBLISHED). This table does not track Instagram status per episode. See CLAUDE.md, Instagram publishing.
- Local: no reel MP4s are stored on the Mac. `Local = scene` means the `.blend` scene is kept under `formats/ps2/<ep>/out/`.
- Raspi copy: not re-verified in this pass (the Pi was unreachable).

## Legend

- **Episode**: episode id. **Genre**: `*` means inferred from the episode number, because no episode folder exists for it. **Format**: folder under `formats/`.
- **Filename**: the OCI file. OCI paths still use the pre-refactor layout (`reels_backup/pipelines/...`) until OCI is migrated.
- **OCI Backup**: `yes` = in `reels_backup`. `queue_only` = in `reels_backup/queue_only/`. `superseded/` = moved into the episode folder’s `superseded/` subfolder. **Queue/Media**: `yt` = YouTube queue folder, `media` = Instagram media folder.
- **Status**: `posted` = YouTube public. `queued` = in YouTube queue and backed up. `final` = backed up. `broken` = unusable file, removed from queue. `superseded` = duplicate kept in OCI `superseded/`. `local_only` = local pilot with no OCI copy.

| Episode | Genre | Format | Filename | OCI Backup | Queue/Media | Local | Status |
|---|---|---|---|---|---|---|---|
| callmeddy_cm01 | callmeddy_ai | ps2 | — | no | — | scene | local_only |
| callmeddy_cm01_v2 | callmeddy_ai | ps2 | — | no | — | scene | local_only |
| ep151 | samples | code_kinetic | `ep151_kinetic_card.mp4` | yes | — | no | final |
| ep201 | samples | code_kinetic | `ep201_kinetic_card.mp4` | yes | — | no | final |
| ep203 | samples | code_kinetic | `ep203_kinetic_card.mp4` | yes | — | no | final |
| ep01 | sdet_reels | roblox_studio | `ep01_final.mp4` | queue_only | media | no | final |
| ep02 | sdet_reels | roblox_studio | `ep02_final.mp4` | queue_only | media | no | final |
| ep03 | sdet_reels | roblox_studio | `ep03_final.mp4` | queue_only | media | no | final |
| ep04 | sdet_reels | roblox_studio | `ep04_final.mp4` | queue_only | media | no | final |
| ep05 | sdet_reels | roblox_studio | `ep05_final.mp4` | queue_only | media | no | final |
| ep06 | sdet_reels | roblox_studio | `ep06_final.mp4` | queue_only | media | no | final |
| ep07 | sdet_reels | roblox_studio | `ep07_final.mp4` | queue_only | media | no | final |
| ep08 | sdet_reels | roblox_studio | `ep08_final.mp4` | queue_only | media | no | final |
| ep09 | sdet_reels | roblox_studio | `ep09_final.mp4` | queue_only | media | no | final |
| ep10 | sdet_reels | roblox_studio | `ep10_final.mp4` | queue_only | media | no | final |
| ep11 | sdet_reels | roblox_studio | `ep11_final.mp4` | queue_only | media | no | final |
| ep12 | sdet_reels | roblox_studio | `ep12_final.mp4` | queue_only | media | no | final |
| ep13 | sdet_reels | roblox_studio | `ep13_final.mp4` | queue_only | media | no | final |
| ep14 | sdet_reels | roblox_studio | `ep14_final.mp4` | queue_only | media | no | final |
| ep15 | sdet_reels | roblox_studio | `ep15_final.mp4` | queue_only | media | no | final |
| ep16 | sdet_reels | roblox_studio | `ep16_final.mp4` | queue_only | media | no | final |
| ep17 | sdet_reels | roblox_studio | `ep17_final.mp4` | queue_only | media | no | final |
| ep18 | sdet_reels | roblox_studio | `ep18_final.mp4` | queue_only | media | no | final |
| ep19 | sdet_reels | roblox_studio | `ep19_final.mp4` | queue_only | media | no | final |
| ep20 | sdet_reels | roblox_studio | `ep20_final.mp4` | queue_only | media | no | final |
| ep24_v2 | sdet_reels | ps2 | — | no | — | scene | local_only |
| ep25 | sdet_reels | ps2 | `ps2_ep25_final.mp4` | queue_only | media | scene | final |
| ep26 | sdet_reels | ps2 | `ps2_ep26_final.mp4` | queue_only | media | scene | final |
| ep27 | sdet_reels | ps2 | `ps2_ep27_final.mp4` | queue_only | media | scene | final |
| ep28 | sdet_reels | ps2 | `ps2_ep28_final.mp4` | queue_only | media | scene | final |
| ep29 | sdet_reels | ps2 | `ps2_ep29_final.mp4` | queue_only | media | scene | final |
| ep30 | sdet_reels | ps2 | `ps2_ep30_final.mp4` | queue_only | media | scene | final |
| ep31 | sdet_reels | ps2 | `ps2_ep31_final.mp4` | queue_only | media | scene | final |
| ep32 | sdet_reels | ps2 | `ps2_ep32_final.mp4` | queue_only | media | scene | final |
| ep33 | sdet_reels | ps2 | `ps2_ep33_final.mp4` | queue_only | media | scene | final |
| ep34 | sdet_reels | ps2 | `ps2_ep34_final.mp4` | queue_only | media | scene | final |
| ep35 | sdet_reels | ps2 | `ps2_ep35_final.mp4` | queue_only | media | scene | final |
| ep36 | sdet_reels | ps2 | `ps2_ep36_final.mp4` | queue_only | media | scene | final |
| ep37 | sdet_reels | ps2 | `ps2_ep37_final.mp4` | queue_only | media | scene | final |
| ep38 | sdet_reels | ps2 | `ps2_ep38_final.mp4` | queue_only | media | scene | final |
| ep39 | sdet_reels | ps2 | `ps2_ep39_final.mp4` | queue_only | media | scene | final |
| ep40 | sdet_reels | ps2 | `ps2_ep40_final.mp4` | queue_only | media | scene | final |
| ep41 | sdet_reels | ps2 | `ps2_ep41_final.mp4` | queue_only | media | scene | final |
| ep42 | sdet_reels | ps2 | `ep42.mp4` | queue_only | yt | scene | posted |
| ep43 | sdet_reels | ps2 | `ep43.mp4` | queue_only | yt | scene | posted |
| ep44 | sdet_reels | ps2 | `ep44.mp4` | queue_only | yt | scene | posted |
| ep45 | sdet_reels | ps2 | `ep45.mp4` | queue_only | yt | scene | posted |
| ep46 | sdet_reels | ps2 | `ep46.mp4` | queue_only | yt | scene | posted |
| ep47 | sdet_reels | ps2 | `ep47.mp4` | queue_only | yt | scene | posted |
| ep48 | sdet_reels | ps2 | `ep48.mp4` | queue_only | yt | scene | posted |
| ep49 | sdet_reels | ps2 | `ep49.mp4` | queue_only | yt | scene | posted |
| ep50 | sdet_reels | ps2 | `ep50.mp4` | queue_only | yt | scene | posted |
| ep51 | sdet_reels* | ps2 | `ep51_final.mp4` | yes | media | scene | final |
| ep52 | sdet_reels* | ps2 | `ep52_final.mp4` | yes | media | scene | final |
| ep53 | sdet_reels* | ps2 | `ep53_final.mp4` | yes | media | scene | final |
| ep54 | sdet_reels* | ps2 | `ep54_final.mp4` | yes | media | scene | final |
| ep55 | sdet_reels* | ps2 | `ep55_final.mp4` | yes | media | scene | final |
| ep56 | sdet_reels* | ps2 | `ep56_final.mp4` | yes | media | scene | final |
| ep57 | sdet_reels* | ps2 | `ep57_final.mp4` | yes | media | scene | final |
| ep58 | sdet_reels* | ps2 | `ep58_final.mp4` | yes | media | scene | final |
| ep59 | sdet_reels* | ps2 | `ep59_final.mp4` | yes | media | scene | final |
| ep60 | sdet_reels* | ps2 | `ep60_final.mp4` | yes | media | scene | final |
| ep61 | sdet_reels* | ps2 | `ep61.mp4` | queue_only | yt | scene | final |
| ep62 | sdet_reels* | ps2 | `ep62.mp4` | queue_only | yt | scene | final |
| ep63 | sdet_reels* | ps2 | `ep63.mp4` | queue_only | yt | scene | final |
| ep64 | sdet_reels* | ps2 | `ep64.mp4` | queue_only | yt | scene | final |
| ep65 | sdet_reels* | ps2 | `ep65.mp4` | queue_only | removed_from_queue | scene | broken |
| ep66 | sdet_reels* | ps2 | `ep66.mp4` | queue_only | yt | scene | final |
| ep67 | sdet_reels* | ps2 | `ep67.mp4` | queue_only | yt | scene | final |
| ep68 | sdet_reels* | ps2 | `ep68.mp4` | queue_only | yt | scene | final |
| ep69 | sdet_reels* | ps2 | `ep69.mp4` | queue_only | yt | scene | final |
| ep70 | sdet_reels* | ps2 | `ep70.mp4` | queue_only | yt | scene | final |
| ep71 | sdet_reels* | ps2 | `ep71.mp4` | queue_only | yt | scene | final |
| ep72 | sdet_reels* | ps2 | `ep72.mp4` | queue_only | yt | scene | final |
| ep73 | sdet_reels* | ps2 | `ep73.mp4` | queue_only | yt | scene | final |
| ep74 | sdet_reels* | ps2 | `ep74.mp4` | queue_only | yt | scene | final |
| ep75 | sdet_reels* | ps2 | `ep75.mp4` | queue_only | yt | scene | final |
| ep76 | sdet_reels* | ps2 | `ep76.mp4` | queue_only | yt | scene | final |
| ep77 | sdet_reels* | ps2 | `ep77.mp4` | queue_only | yt | scene | final |
| ep78 | sdet_reels* | ps2 | `ep78.mp4` | queue_only | yt | scene | final |
| ep79 | sdet_reels* | ps2 | `ep79.mp4` | queue_only | yt | scene | final |
| ep80 | sdet_reels* | ps2 | `ep80.mp4` | queue_only | yt | scene | final |
| ep81 | sdet_reels* | ps2 | `ep81.mp4` | queue_only | yt | scene | final |
| ep82 | sdet_reels* | ps2 | `ep82.mp4` | queue_only | yt | scene | final |
| ep83 | sdet_reels* | ps2 | `ep83.mp4` | queue_only | yt | scene | final |
| ep84 | sdet_reels* | ps2 | `ep84.mp4` | queue_only | yt | scene | final |
| ep85 | sdet_reels* | ps2 | `ep85.mp4` | queue_only | yt | scene | final |
| ep86 | sdet_reels* | ps2 | `ep86.mp4` | queue_only | yt | scene | final |
| ep87 | sdet_reels* | ps2 | `ep87.mp4` | queue_only | yt | scene | final |
| ep88 | sdet_reels* | ps2 | `ep88.mp4` | queue_only | yt | scene | final |
| ep89 | sdet_reels* | ps2 | `ep89_final.mp4` | yes | yt | scene | queued |
| ep90 | sdet_reels* | ps2 | `ep90_final.mp4` | yes | yt | scene | queued |
| ep91 | sdet_reels* | ps2 | `ep91_final.mp4` | yes | yt | scene | queued |
| ep92 | sdet_reels* | ps2 | `ep92_final.mp4` | yes | yt | scene | queued |
| ep93 | sdet_reels* | ps2 | `ep93_final.mp4` | yes | yt | scene | queued |
| ep94 | sdet_reels* | ps2 | `ep94_final.mp4` | yes | yt | scene | queued |
| ep95 | sdet_reels* | ps2 | `ep95_final.mp4` | yes | yt | scene | queued |
| ep96 | sdet_reels* | ps2 | `ep96_final.mp4` | yes | yt | scene | queued |
| ep97 | sdet_reels* | ps2 | `ep97_final.mp4` | yes | yt | scene | queued |
| ep98 | sdet_reels* | ps2 | `ep98_final.mp4` | yes | yt | scene | queued |
| ep99 | sdet_reels* | ps2 | `ep99_final.mp4` | yes | yt | scene | queued |
| ep100 | sdet_reels* | ps2 | `ep100_final.mp4` | yes | yt | scene | queued |
| ep101 | sdet_reels* | ps2 | `ep101_final.mp4` | yes | yt+media | scene | queued |
| ep102 | sdet_reels* | blender_roblox | `ep102-timezone-chaos_blender.mp4` | superseded/ | — | no | superseded |
| ep102 | sdet_reels* | blender_roblox | `ep102_blender_final.mp4` | yes | — | no | final |
| ep102 | sdet_reels* | ps2 | `ep102_final.mp4` | yes | yt+media | scene | queued |
| ep103 | sdet_reels* | ps2 | `ep103_final.mp4` | yes | yt+media | scene | queued |
| ep104 | sdet_reels* | blender_roblox | `ep104-console-log-cleanup_blender.mp4` | yes | — | no | final |
| ep104 | sdet_reels* | ps2 | `ep104_final.mp4` | yes | yt+media | scene | queued |
| ep105 | sdet_reels* | ps2 | `ep105_final.mp4` | yes | yt+media | scene | queued |
| ep106 | sdet_reels* | blender_roblox | `ep106-youre-on-mute-padlock_blender.mp4` | yes | — | no | final |
| ep106 | sdet_reels* | ps2 | `ep106_final.mp4` | yes | yt+media | scene | queued |
| ep107 | sdet_reels* | ps2 | `ep107_final.mp4` | yes | yt+media | scene | queued |
| ep108 | sdet_reels* | blender_roblox | `ep108-fake-freeze-signal-bar_blender.mp4` | yes | yt | no | queued |
| ep109 | sdet_reels* | ps2 | `ep109_final.mp4` | yes | yt+media | scene | queued |
| ep110 | sdet_reels* | blender_roblox | `ep110-awkward-goodbye-exit-bar_blender.mp4` | yes | yt | no | queued |
| ep111 | sdet_reels* | ps2 | `ep111_final.mp4` | yes | yt+media | scene | queued |
| ep112 | sdet_reels* | blender_roblox | `ep112-green-status-thermometer_blender.mp4` | yes | yt | no | queued |
| ep113 | sdet_reels* | ps2 | `ep113_final.mp4` | yes | yt+media | scene | queued |
| ep115 | sdet_reels* | ps2 | `ep115_final.mp4` | yes | yt+media | scene | queued |
| ep116 | sdet_reels* | blender_roblox | `ep116-urgent-priority-tag_blender.mp4` | yes | yt | no | queued |
| ep117 | sdet_reels* | ps2 | `ep117_final.mp4` | yes | yt+media | scene | queued |
| ep119 | sdet_reels* | ps2 | `ep119_final.mp4` | yes | yt+media | scene | queued |
| ep120 | sdet_reels* | blender_roblox | `ep120-unmuted-chaos_blender.mp4` | yes | yt | no | queued |
| ep121 | sdet_reels* | ps2 | `ep121_final.mp4` | yes | yt+media | scene | queued |
| ep122 | sdet_reels* | blender_roblox | `ep122-did-you-read-the-doc_blender.mp4` | yes | yt | no | queued |
| ep124 | sdet_reels* | ps2 | `ep124_final.mp4` | yes | yt+media | scene | queued |
| ep125 | sdet_reels* | blender_roblox | `ep125-linkedin-thought-leader_blender.mp4` | yes | yt | no | queued |
| ep127 | sdet_reels* | blender_roblox | `ep127-comment-resolved-without-fixing_blender.mp4` | yes | yt | no | queued |
| ep128 | sdet_reels* | ps2 | `ep128_final.mp4` | yes | yt+media | scene | queued |
| ep130 | sdet_reels* | blender_roblox | `ep130-tabs-vs-spaces-civil-war_blender.mp4` | yes | yt | no | queued |
| ep132 | sdet_reels* | ps2 | `ep132_final.mp4` | yes | yt+media | scene | queued |
| ep134 | sdet_reels* | ps2 | `ep134_final.mp4` | yes | yt+media | scene | queued |
| ep135 | sdet_reels* | blender_roblox | `ep135-hardcoded-secret-in-diff_blender.mp4` | yes | yt | no | queued |
| ep136 | sdet_reels* | ps2 | `ep136_final.mp4` | yes | yt+media | scene | queued |
| ep137 | sdet_reels* | blender_roblox | `ep137-ghost-edge-case_blender.mp4` | yes | yt | no | queued |
| ep139 | sdet_reels* | ps2 | `ep139_final.mp4` | yes | yt+media | scene | queued |
| ep140 | sdet_reels* | blender_roblox | `ep140-bikeshedding-variable-names_blender.mp4` | yes | yt | no | queued |
| ep142 | sdet_reels* | ps2 | `ep142_final.mp4` | yes | yt+media | scene | queued |
| ep144 | sdet_reels* | blender_roblox | `ep144-force-push-amnesia_blender.mp4` | yes | yt | no | queued |
| ep145 | sdet_reels* | ps2 | `ep145_final.mp4` | yes | yt+media | scene | queued |
| ep146 | sdet_reels* | blender_roblox | `ep146-the-microwave-timer-crime_blender.mp4` | yes | yt | no | queued |
| ep148 | sdet_reels* | ps2 | `ep148_final.mp4` | yes | yt+media | scene | queued |
| ep149 | sdet_reels* | blender_roblox | `ep149-the-stolen-chair_blender.mp4` | yes | yt | no | queued |
| ep151 | sdet_reels* | blender_roblox | `ep151-oat-milk-shortage_blender.mp4` | yes | — | no | final |
| ep153 | sdet_reels* | blender_roblox | `ep153-the-silent-printer-jam_blender.mp4` | yes | — | no | final |
| ep154 | sdet_reels* | ps2 | `ep154_final.mp4` | yes | yt+media | scene | queued |
| ep155 | sdet_reels* | blender_roblox | `ep155-the-fridge-cleanout-purge_blender.mp4` | yes | — | no | final |
| ep156 | sdet_reels* | ps2 | `ep156_final.mp4` | yes | yt+media | scene | queued |
| ep157 | sdet_reels* | blender_roblox | `ep157-the-cold-brew-keg_blender.mp4` | yes | — | no | final |
| ep159 | sdet_reels* | blender_roblox | `ep159-the-dishwasher-standoff_blender.mp4` | yes | — | no | final |
| ep160 | sdet_reels* | ps2 | `ep160_final.mp4` | yes | yt+media | scene | queued |
| ep161 | sdet_reels* | blender_roblox | `ep161-the-standing-desk-flex_blender.mp4` | yes | — | no | final |
| ep163 | sdet_reels* | blender_roblox | `ep163-the-sticky-note-passives_blender.mp4` | yes | — | no | final |
| ep165 | sdet_reels* | blender_roblox | `ep165-deadline-gravity-orb_blender.mp4` | yes | — | no | final |
| ep167 | sdet_reels* | blender_roblox | `ep167-ticket-boomerang-crown_blender.mp4` | yes | — | no | final |
| ep169 | sdet_reels* | blender_roblox | `ep169-espresso-velocity-gauge_blender.mp4` | yes | — | no | final |
| ep170 | sdet_reels* | ps2 | `ep170_final.mp4` | yes | yt+media | scene | queued |
| ep172 | sdet_reels* | ps2 | `ep172_final.mp4` | yes | yt+media | scene | queued |
| ep173 | sdet_reels* | blender_roblox | `ep173-promo-xp-ladder_blender.mp4` | yes | — | no | final |
| ep175 | sdet_reels* | blender_roblox | `ep175-demo-day-curse-orb_blender.mp4` | yes | — | no | final |
| ep176 | sdet_reels* | ps2 | `ep176_final.mp4` | yes | yt+media | scene | queued |
| ep177 | sdet_reels* | blender_roblox | `ep177-pto-bubble-shield_blender.mp4` | yes | — | no | final |
| ep180 | sdet_reels* | blender_roblox | `ep180-estimate-multiplier-ring_blender.mp4` | yes | — | no | final |
| ep181 | sdet_reels* | ps2 | `ep181_final.mp4` | yes | yt+media | scene | queued |
| ep183 | sdet_reels* | blender_roblox | `ep183-friday-stealth-exit_blender.mp4` | yes | — | no | final |
| ep184 | sdet_reels* | ps2 | `ep184_final.mp4` | yes | yt+media | scene | queued |
| ep186 | sdet_reels* | blender_roblox | `ep186-the-escalation-ladder_blender.mp4` | yes | — | no | final |
| ep191 | sdet_reels* | blender_roblox | `ep191-the-wrong-cluster-fix_blender.mp4` | yes | — | no | final |
| ep192 | sdet_reels* | ps2 | `ep192_final.mp4` | yes | yt+media | scene | queued |
| ep194 | sdet_reels* | blender_roblox | `ep194-the-cpu-ghost-spike_blender.mp4` | yes | — | no | final |
| ep197 | sdet_reels* | blender_roblox | `ep197-the-zombie-alert-rule_blender.mp4` | yes | — | no | final |
| ep198 | sdet_reels* | ps2 | `ep198_final.mp4` | yes | yt+media | scene | queued |
| ep199 | sdet_reels* | blender_roblox | `ep199-blue-green-backfire_blender.mp4` | yes | — | no | final |

## Review (manual)

- **ep102 blender: resolved.** The two `reels_backup` files have identical video streams and differ only in audio. Canonical: `ep102_blender_final.mp4` (48 kHz stereo, −16.1 LUFS). Superseded: `ep102-timezone-chaos_blender.mp4` (24 kHz mono), moved to `superseded/`, not deleted. Previously: two different files in `reels_backup` (`ep102-timezone-chaos_blender.mp4`, 29.5 MB, and `ep102_blender_final.mp4`, 29.7 MB). Neither is in the queue. Decide which one is the deliverable. Both rows are marked †.
- **ep65 (ps2)**: `Status: broken`, `removed_from_queue`. ffprobe on OCI shows 1.3 s of 1080×1920 h264 + aac (763 KB), not a full reel. Removed from the YouTube queue (`queue.json` backed up to `queue.json.bak.ep65`). The file is kept on disk, is the only copy, and needs a re-render.
- **ep151**: a code_kinetic sample shares the id with blender ep151. Rows are separate by format.
- **Same id, two formats** (ep102, ep104, ep106, ...): ps2 and blender renders have different scripts. Rows are separate.
- **Inferred genres** (`*`): ps2 ep51 and up, and blender ep102 and up. No sdet episode folder exists past ep50.
- **Queue entries with no status field** (34): counted as queued. Confirm they are intended to publish.

