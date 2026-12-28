# .agents/skills

Repo-local skills for blox-office. Each folder has a `SKILL.md` with inputs, outputs, guardrails and a verify command.

- Repo-local: `repo-layout-and-guards`, `episode-scaffold-and-validate`, `audio-captions-mix`, `blender-shorts-pipeline`, `publish-dry-run`.
- External: `roblox-*` packs. These are upstream copies and are gitignored here. Canonical copies belong in `agent-workspace/skills/`. Do not copy them into `~/.claude/skills/`.

Add a skill here only when it is specific to this repo. Put general skills upstream.
