# Changelog

All notable commit-by-commit progressions for this project are documented here (most recent first).

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed duplicate root agent, keylogger, and command copies so `setup/` is the single home for the agent.
Added a root `opencode.json` that registers the nested skill, loads `setup/AGENTS.md`, and defines `/commit` from `setup/COMMIT_COMMAND.md`.
Renamed the app folder from `SRC/` to `Source-Code/` and rewrote `PROMPT.md` as a five-step build plan with commit checkpoints, screenshots, APK, and AAB output.
Removed a previously tracked generated APK and repointed setup docs, the skill, and `update_changelog.py` to `setup/` paths.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the `/commit` slash command.
Documented the changelog workflow in `AGENTS.md` and `PROMPT.md`.
Added the keylogger source and scripts under `setup/keylogger/Windows/`.
Captured the initial project template, including its documentation and assets.
