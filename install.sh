#!/usr/bin/env bash
# Install brain-hands and its Python dependencies (Playwright + Chromium).
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="$HOME/.local/share/brain-hands/venv"
BIN_DIR="$HOME/bin"
TARGET="$BIN_DIR/brain-hands"

echo "==> Preparing Python venv at $VENV_DIR"
if ! "$HOME/.local/share/brain-hands/venv/bin/python" -m pip --version >/dev/null 2>&1; then
    echo "    python3-venv missing; trying python3 -m venv ..."
    python3 -m venv "$VENV_DIR" || {
        echo "ERROR: python3 -m venv failed. Install python3-venv (e.g. sudo apt install python3-venv) and re-run."
        exit 1
    }
    if ! "$VENV_DIR/bin/python" -m pip --version >/dev/null 2>&1; then
        echo "ERROR: venv created but pip is missing; install python3-venv and re-run."
        exit 1
    fi
fi

echo "==> Installing playwright"
"$VENV_DIR/bin/pip" install -U playwright

echo "==> Installing Chromium browser"
"$VENV_DIR/bin/playwright" install chromium

echo "==> Installing brain-hands to $TARGET"
mkdir -p "$BIN_DIR"
# Point the shebang at the venv Python.
sed -i "1s|.*|#!$VENV_DIR/bin/python3|" "$REPO_DIR/brain-hands"
install -m 0755 "$REPO_DIR/brain-hands" "$TARGET"

# Ensure ~/bin is on PATH in ~/.bashrc.
if ! grep -q '~/bin' "$HOME/.bashrc" 2>/dev/null; then
    printf '\n# brain-hands CLI\ncase ":$PATH:" in\n  *":$HOME/bin:"*) ;;\n  *) export PATH="$HOME/bin:$PATH" ;;\nesac\n' >> "$HOME/.bashrc"
fi

echo "==> Done. Verify with:"
echo "    brain-hands --help"
echo "    brain-hands login        # sign in once (opens a browser window)"
