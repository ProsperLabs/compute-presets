#!/bin/bash
# boxes/pytorch: PyTorch 2.15 with CUDA 13.2, torchvision and NumPy, in a virtual environment of its own.
#
# The Prosperlabs console runs this as root, last, once the box is ready (README.md, "How a box applies a preset"),
# with PRESET_NAME, PRESET_DIR (this folder), PRESET_ENVS (/data/envs, or /opt/prosperlabs/envs when /data is not
# mounted) and PRESET_LOG. Idempotent: the environment is made again only when requirements.txt changes.
set -euo pipefail
LOG="${PRESET_LOG:-/var/log/prosperlabs-preset.log}"
exec >>"$LOG" 2>&1
NAME=pytorch
log() { echo "[$NAME] $(date -u +%FT%TZ) $*"; }
HERE="$(cd "$(dirname "$0")" && pwd)"
ENVS="${PRESET_ENVS:-/opt/prosperlabs/envs}"
VENV="$ENVS/$NAME"
export DEBIAN_FRONTEND=noninteractive PIP_DISABLE_PIP_VERSION_CHECK=1 PIP_NO_INPUT=1
if mountpoint -q /data; then export PIP_CACHE_DIR=/data/cache/pip; fi

# Ubuntu's packages. The image may still be updating itself as it starts: apt waits for its locks.
apt_install() {
  for _ in $(seq 1 60); do apt-get -o DPkg::Lock::Timeout=600 update -qq && break; sleep 10; done
  apt-get -o DPkg::Lock::Timeout=600 install -y -qq --no-install-recommends "$@"
}
dpkg -s python3-venv >/dev/null 2>&1 || { log "installing python3-venv"; apt_install python3-venv; }

# The environment, from requirements.txt: made again only when it changes, so a later box on the same /data is quick.
want="$(sha256sum "$HERE/requirements.txt" | cut -d' ' -f1)"
if [ "$(cat "$VENV/.prosperlabs-requirements" 2>/dev/null || true)" != "$want" ]; then
  log "installing the environment into $VENV (a few GB)"
  rm -rf "$VENV"
  mkdir -p "$ENVS"
  python3 -m venv "$VENV"
  "$VENV/bin/pip" install --quiet -r "$HERE/requirements.txt"
  echo "$want" > "$VENV/.prosperlabs-requirements"
else
  log "the environment is in place"
fi

cat > "/etc/profile.d/prosperlabs-preset-$NAME.sh" <<EOF_PROFILE
# The pytorch preset (ProsperLabs/compute-presets, boxes/pytorch): . "\$PYTORCH_ENV/bin/activate" to use it.
export PYTORCH_ENV="$VENV"
EOF_PROFILE

# The GPU, as PyTorch sees it: a box where CUDA does not answer has not got this preset.
"$VENV/bin/python" - <<'PY'
import sys
import torch
print("torch", torch.__version__, "CUDA", torch.version.cuda, "available", torch.cuda.is_available())
if not torch.cuda.is_available():
    sys.exit("PyTorch sees no GPU: the driver may be older than CUDA 13.2 needs (580 or later)")
x = torch.ones(256, 256, device="cuda")
print("device", torch.cuda.get_device_name(0), "check", float((x @ x).sum()))
PY
log "done"
