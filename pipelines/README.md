# pipelines

Compatibility folder. Render engines live in `formats/` (index: `formats/README.md`). The old paths below are symlinks to the new folders, so old commands still resolve. The symlinks are local and not committed.

| Legacy path (symlink) | New home | Track | Start here |
|---|---|---|---|
| `roblox/` | `formats/roblox_studio/` | Roblox Studio + Lune + OBS capture, ep01–ep22 | `formats/roblox_studio/RUNBOOK.md` |
| `blender/` | `formats/blender_roblox/` | Blender (bpy) renderer for blender_roblox packs, ep23+ | `formats/blender_roblox/README.md` |
| `blender/ps2_pilot/` | `formats/ps2/` | PS2 look, S2–S5 season builds and cm01 variants | `formats/ps2/batch/` |
| `code_kinetic/` | `formats/code_kinetic/` | Kinetic cards, terminal diffs, state meters | `formats/code_kinetic/RESEARCH_REPORT.md` |
| `local_3d_reel/` | `formats/local_3d/` | Blender EEVEE loader for rigged 3D assets | `formats/local_3d/` |
| `realistic_reel/` | `formats/realistic/` | AI-still reels | `formats/PLAYBOOK.md` |
| `_archive/` | not moved (real folder) | packaged skill zips, archive only, gitignored | none |

Repo-local skills for these pipelines live in `.agents/skills/`:

| Skill | Use it for |
|---|---|
| `repo-layout-and-guards` | ownership, locked files, base hashes, secret scan, `git mv` rules |
| `episode-scaffold-and-validate` | `setup_ep.sh`, `validate_rbxl.luau --cast`, `sync_timings.py --check` |
| `audio-captions-mix` | `vo_timing.json`, `captions.ass`, `mix.sh`, loudness targets |
| `blender-shorts-pipeline` | `render_episode.py` workflow, asset cache, contact-sheet QA |
| `publish-dry-run` | `ig_publish.py` and `ig_schedule.py` safety gate |

External `roblox-*` skill packs also sit in `.agents/skills/`. They are not versioned here.
