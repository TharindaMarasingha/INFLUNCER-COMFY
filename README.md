# ComfyUI custom nodes backup

Full copy of my ComfyUI `custom_nodes`, plus a one-click installer.

## Restore on a new pod

```bash
git clone --depth 1 https://github.com/TharindaMarasingha/INFLUNCER-COMFY.git /workspace/comfy-nodes-backup \
  && bash /workspace/comfy-nodes-backup/install.sh
```

Restart ComfyUI afterwards. If ComfyUI lives elsewhere: `COMFY_DIR=/path/to/ComfyUI bash install.sh`.

Existing node folders are left alone unless you pass `FORCE=1`.

## Update the backup

```bash
bash /workspace/comfy-nodes-backup/backup.sh
git -C /workspace/comfy-nodes-backup commit -am "snapshot $(date -u +%F)" && git push
```

## Contents

| Path | What it is |
|---|---|
| `custom_nodes/` | the node folders themselves, `.git` and `__pycache__` stripped |
| `nodes.txt` | origin and commit of each node |
| `pip-freeze.txt` | venv packages at backup time (reference only) |
| `install.sh` | copies nodes into place, installs each `requirements.txt` |
| `backup.sh` | refreshes `custom_nodes/`, `nodes.txt`, `pip-freeze.txt` |

## Options

| Var | Default | Purpose |
|---|---|---|
| `COMFY_DIR` | `/workspace/ComfyUI` | ComfyUI root |
| `FORCE` | `0` | `1` overwrites node folders that already exist |
| `SKIP_DEPS` | `0` | `1` copies nodes without running pip |
| `PY` | `python3` | Python used for `pip install` |

Weights are not in here — `.gitignore` blocks `*.safetensors`, `*.ckpt`, `*.pt`. `pip-freeze.txt` is a record, not something `install.sh` applies; installing it wholesale would fight your pod's torch build.

## Private repo

```bash
git clone --depth 1 https://$GITHUB_TOKEN@github.com/TharindaMarasingha/INFLUNCER-COMFY.git /workspace/comfy-nodes-backup
```

Keep the token in an env var — a token typed into the URL lands in your shell history.
