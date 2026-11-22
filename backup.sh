#!/usr/bin/env bash
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -z "${COMFY_DIR:-}" ]; then
  for c in /workspace/runpod-slim/ComfyUI /workspace/ComfyUI /ComfyUI "$HOME/ComfyUI"; do
    [ -f "$c/main.py" ] && COMFY_DIR="$c" && break
  done
fi
SRC="$COMFY_DIR/custom_nodes"
rsync -a --delete --exclude='.git/' --exclude='__pycache__/' --exclude='.disabled/' --exclude='*.pyc' \
  --exclude='/example_node.py.example' --exclude='/websocket_image_save.py' "$SRC/" "$REPO_DIR/custom_nodes/"
: > "$REPO_DIR/nodes.txt"
for d in "$SRC"/*/; do
  n="$(basename "$d")"; [ "$n" = __pycache__ ] && continue
  if [ -d "$d/.git" ]; then
    echo "$n | $(git -C "$d" config --get remote.origin.url) | $(git -C "$d" rev-parse HEAD)" >> "$REPO_DIR/nodes.txt"
  else
    ver="$(grep -m1 -E '^version' "$d/pyproject.toml" 2>/dev/null | cut -d'"' -f2 || true)"
    echo "$n | registry | ${ver:-unknown}" >> "$REPO_DIR/nodes.txt"
  fi
done
for v in "$COMFY_DIR"/.venv*/bin/python "$COMFY_DIR"/venv/bin/python; do
  [ -x "$v" ] && "$v" -m pip freeze > "$REPO_DIR/pip-freeze.txt" && break
done
cd "$REPO_DIR"
git add -A .
git add -A -f custom_nodes
git commit -m "Backup custom nodes $(date -u +%Y-%m-%d)" || echo "Nothing new to commit"
bash /workspace/push.sh
