# pipelines

Production runbooks and tooling, one folder per render track.

| Folder | Track | Status | Start here |
|---|---|---|---|
| `roblox/` | Roblox Studio + Lune + OBS capture | ep01–ep22 (cm01 Roblox place is legacy) | `roblox/RUNBOOK.md` |
| `blender/` | Blender (bpy) renderer, PS2 look | active for ep23 onward and cm01 onward (cm01 variants under `ps2_pilot/`) | `blender/README.md` |
| `_archive/` | packaged skill zips (`*.zip`) | archive only, gitignored | none |

Repo-local skills for these pipelines live in `.agents/skills/`:

| Skill | Use it for |
|---|---|
| `repo-layout-and-guards` | ownership, locked files, base hashes, secret scan, `git mv` rules |
| `episode-scaffold-and-validate` | `setup_ep.sh`, `validate_rbxl.luau --cast`, `sync_timings.py --check` |
| `audio-captions-mix` | `vo_timing.json`, `captions.ass`, `mix.sh`, loudness targets |
| `blender-shorts-pipeline` | `render_episode.py` workflow, asset cache, contact-sheet QA |
| `publish-dry-run` | `ig_publish.py` and `ig_schedule.py` safety gate |

External `roblox-*` skill packs also sit in `.agents/skills/`. They are not versioned here.
