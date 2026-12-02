# FitBot (Workout Tracker Bot)

Discord bot where a group sets a shared workout goal, records daily exercise amounts, claims rest days (2 per person per week), and gets scheduled progress posts. Slash commands (`/create_goal`, `/join_goal`, `/record_workout`, `/fix_progress`, `/completed_full`, `/completed_half`, `/view_progress`, `/view_goal`, `/delete_goal`, `/list_participants`, `/claim_rest`, `/change_goal`). Global rules are in `~/.grok/AGENTS.md`; this file adds repo specifics.

## Stack
- Python 3.10, `discord.py`, `python-dotenv`, `pytz`. Everything is in `bot.py` (~440 lines). State is a JSON file `workout_data.json` next to the code (git-ignored; mounted from the host by compose). Daily reset at midnight in `TIMEZONE`.
- Env (`.env`, git-ignored; copy from `.env.example`): `DISCORD_TOKEN` (secret), `TIMEZONE` (default America/New_York).
- This is a bot, not a web app: there is no UI or port.

## Run / test / build
- Local: `python3 -m venv .venv && . .venv/bin/activate && pip install -r requirements.txt`, create `.env`, `python bot.py`. A real run needs a Discord token; don't use Jason's real token for experiments, and never print it.
- There are no automated tests. At minimum run `python3 -m py_compile bot.py` and, when changing logic, exercise the pure helpers (e.g. `load_data`/`save_data`, progress message builders) against a temp copy of the data file.
- Docker: `docker compose up -d --build` (`docker-compose.yml` mounts `./workout_data.json:/app/workout_data.json`, `restart: always`). Logs: `docker compose logs -f`.

## Version
- Source of truth: `__version__` in `bot.py` (currently `1.0.0`). Bump patch for fixes, minor for features on every change. If you add a version display, show plain `vX.Y.Z` only.

## Release flow
Push to `main` (or a `v*` tag) -> GitHub Actions `.github/workflows/docker-publish.yml` builds amd64+arm64 and pushes `ghcr.io/moviemakr1620/fitbot` tags `latest`, the semantic version, and a short SHA (plus semver on git tags) -> Portainer/Dockhand pulls `:latest`. `docker-compose.yml` sets that image and keeps `build:` as a local fallback (`docker compose up -d --build`). Verify with `gh run list --limit 3` / `gh run watch`. New GHCR packages default to private; make the package public or log in to ghcr.io in Portainer. This is a bot (no published port).

## Rules specific to this repo
- **Backward compatibility with `workout_data.json` is critical:** it holds live goals, participants and progress. Never change its structure in a way that breaks existing files; add new keys with defaults when loading, and keep old keys readable. Never delete or overwrite the file in tests - use a copy.
- Keep slash command names and option names stable (users have them memorized; renaming breaks muscle memory). Add new commands instead.
- No secrets in git or logs: `DISCORD_TOKEN` stays in `.env` only; `.env` and `workout_data.json` stay git-ignored.
- Compose has no web port (bot only). If a port is ever added, use `ports:` not `expose:`.
- Update `README.md` when commands, env vars or setup steps change.
