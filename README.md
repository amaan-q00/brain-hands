# brain-hands

A stateful multi-turn orchestrator that pairs **OpenCode** (local "Hands": file collection and mechanical edits) with **Web Gemini** (remote "Brain": architectural planning) inside one persistent Chromium browser session.

The CLI drives `https://gemini.google.com/app` through Playwright using a persistent browser profile, so conversation history is kept in the same chat thread without re-uploading the repository dump on every turn.

## Requirements

- Linux (tested on Ubuntu/Mint) with Python 3.11+.
- `opencode` on PATH (OpenCode).
- A graphical session for the first login (the browser window is opened headed during `brain-hands login`; later commands run headless unless `--headed` is passed).

## Install

Run the installer:

```bash
git clone <repo-url> ~/code/brain-hands
cd ~/code/brain-hands
./install.sh
```

`install.sh` creates a venv at `~/.local/share/brain-hands/venv`, installs `playwright`, downloads Chromium, rewrites the `brain-hands` shebang to point at that venv, and copies the CLI to `~/bin/brain-hands`. It also adds `~/bin` to `~/.bashrc`.

Manual alternative: create the venv with `python3 -m venv ~/.local/share/brain-hands/venv` (you may need `sudo apt install python3-venv`), then:

```bash
~/.local/share/brain-hands/venv/bin/pip install -U playwright
~/.local/share/brain-hands/venv/bin/playwright install chromium
sed -i "1s|.*|#!$HOME/.local/share/brain-hands/venv/bin/python3|" brain-hands
chmod +x brain-hands
cp brain-hands ~/bin/brain-hands
```

## First-time setup

```bash
brain-hands login
```

This opens a headed Chromium window on `https://gemini.google.com/app`. Log into your Google account, then press Enter in the terminal to save the persistent profile. (Run this once per machine.)

## Config file

Run `brain-hands init` to generate `./brain-hands.orch.json` in the current directory (use `--force` to overwrite). The file is merged over built-in defaults; CLI flags (`--model`, `--headed`/`--headless`) override config values.

## Usage

All commands run from the repository you want to work on (state is stored in `.git/brain_hands_session.json`).

### Kick off a feature (default: collects core files and pastes the dump as text into Gemini's input box)

```bash
brain-hands start "Refactor MatchIt hints to 3 solid red/black/yellow balls, 500ms default scan, locked until cleared"
```

### Attach the collected dump as a file instead of pasting it

```bash
brain-hands start "Refactor MatchIt hints to 3 solid red/black/yellow balls, 500ms default scan, locked until cleared" --file
```

### Iterate in the same Gemini chat (no dump re-upload)

```bash
brain-hands next "Make the yellow ball slightly darker gold so it's readable on white tiles"
```

### Regenerate the dump and paste it as text (on `next`)

```bash
brain-hands next "Also check callers of the helper" --refresh-dump
```

### Auto-heal a build/runtime failure in the same chat

```bash
brain-hands fix "./gradlew assembleDebug" --run
brain-hands fix "error: cannot find symbol X"   # literal error text
```

### Start fresh

```bash
brain-hands reset
```

## Flags

- `--headed` (or default): show the browser window for debugging; `--headless` hides it. Heading is the default.
- `--file` on `start`, `next`, and `fix`: attach the collected dump via Gemini's file upload input instead of pasting it as text into the input box.
- `--refresh-dump` on `next`: regenerate the dump and paste it as text.
- `--no-dump` on `start`: skip context collection and dump injection entirely (text prompt only).
- `--model` (on `start`, `next`, `fix`): OpenCode model ID (default `opencode/hy4-flash-free`).

## Session state

Session state is stored per-project in `.git/brain_hands_session.json` (so it does not pollute `git status`), including the active Gemini conversation URL. Dump/plan files live in `/home/amaan/opencode-tmp/brain_hands_dump.md` and `brain_hands_plan.md` by default (override with `BRAIN_HANDS_TMP_DIR`, `BRAIN_HANDS_DUMP_PATH`, or `BRAIN_HANDS_PLAN_PATH`).
