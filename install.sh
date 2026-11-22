#!/usr/bin/env bash
# One-click restore. Usage: bash install.sh  |  COMFY_DIR=/path/to/ComfyUI bash install.sh
set -uo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -z "${COMFY_DIR:-}" ]; then
  for c in /workspace/runpod-slim/ComfyUI /workspace/ComfyUI /ComfyUI "$HOME/ComfyUI"; do
    [ -f "$c/main.py" ] && COMFY_DIR="$c" && break
  done
fi
[ -f "${COMFY_DIR:-}/main.py" ] || { echo "ERROR: ComfyUI not found. Use: COMFY_DIR=/path bash install.sh"; exit 1; }
PY="${PYTHON:-}"
if [ -z "$PY" ]; then
  for v in "$COMFY_DIR"/.venv*/bin/python "$COMFY_DIR"/venv/bin/python; do [ -x "$v" ] && PY="$v" && break; done
fi
PY="${PY:-$(command -v python3)}"
echo "ComfyUI: $COMFY_DIR"; echo "Python : $PY"
mkdir -p "$COMFY_DIR/custom_nodes"
rsync -a "$REPO_DIR/custom_nodes/" "$COMFY_DIR/custom_nodes/" 2>/dev/null || cp -a "$REPO_DIR/custom_nodes/." "$COMFY_DIR/custom_nodes/"
FAILED=()
for d in "$REPO_DIR"/custom_nodes/*/; do
  name="$(basename "$d")"; node="$COMFY_DIR/custom_nodes/$name"
  if [ -f "$node/requirements.txt" ]; then echo "== $name: requirements =="; "$PY" -m pip install -r "$node/requirements.txt" || FAILED+=("$name req"); fi
  if [ -f "$node/install.py" ]; then echo "== $name: install.py =="; (cd "$node" && "$PY" install.py) || FAILED+=("$name install.py"); fi
done
if [ ${#FAILED[@]} -eq 0 ]; then echo "DONE - restart ComfyUI."; else echo "DONE with errors:"; printf '  - %s\n' "${FAILED[@]}"; exit 1; fi
