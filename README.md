# ComfyUI custom nodes backup

Full copy of my ComfyUI `custom_nodes`, plus a one-click installer.

## Restore on a new pod

```bash
git clone --depth 1 https://github.com/TharindaMarasingha/INFLUNCER-COMFY.git /workspace/comfy-nodes-backup \
  && bash /workspace/comfy-nodes-backup/install.sh
```

Restart ComfyUI afterwards. If ComfyUI lives elsewhere: `COMFY_DIR=/path/to/ComfyUI bash install.sh`.

## Update the backup

```bash
bash /workspace/comfy-nodes-backup/backup.sh
```

- `nodes.txt` - origin and version of each node
- `pip-freeze.txt` - venv packages at backup time (reference only)
