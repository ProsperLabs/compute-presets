#!/bin/bash
# boxes/base: CUDA and Python 3 as the box's image has them, and uv, nothing else.
#
# The Prosperlabs console runs this as root, last, once the box is ready (README.md, "How a box applies a preset"),
# with PRESET_NAME, PRESET_DIR (this folder), PRESET_ENVS (/data/envs, or /opt/prosperlabs/envs when /data is not
# mounted) and PRESET_LOG. Idempotent: run again, it changes nothing that is in place.
set -euo pipefail
LOG="${PRESET_LOG:-/var/log/prosperlabs-preset.log}"
exec >>"$LOG" 2>&1
log() { echo "[base] $(date -u +%FT%TZ) $*"; }
HERE="$(cd "$(dirname "$0")" && pwd)"
ENVS="${PRESET_ENVS:-/opt/prosperlabs/envs}"
export DEBIAN_FRONTEND=noninteractive PIP_DISABLE_PIP_VERSION_CHECK=1 PIP_NO_INPUT=1
if mountpoint -q /data; then export PIP_CACHE_DIR=/data/cache/pip; fi

# Ubuntu's packages. The image may still be updating itself as it starts: apt waits for its locks.
apt_install() {
  for _ in $(seq 1 60); do apt-get -o DPkg::Lock::Timeout=600 update -qq && break; sleep 10; done
  apt-get -o DPkg::Lock::Timeout=600 install -y -qq --no-install-recommends "$@"
}
need=()
for p in python3-venv python3-pip; do dpkg -s "$p" >/dev/null 2>&1 || need+=("$p"); done
if [ "${#need[@]}" -gt 0 ]; then log "installing ${need[*]}"; apt_install "${need[@]}"; fi

# uv from PyPI, in a virtual environment of its own, made again only when requirements.txt changes.
UVENV="$ENVS/uv"
want="$(sha256sum "$HERE/requirements.txt" | cut -d' ' -f1)"
if [ "$(cat "$UVENV/.prosperlabs-requirements" 2>/dev/null || true)" != "$want" ]; then
  log "installing uv into $UVENV"
  rm -rf "$UVENV"
  mkdir -p "$ENVS"
  python3 -m venv "$UVENV"
  "$UVENV/bin/pip" install --quiet -r "$HERE/requirements.txt"
  echo "$want" > "$UVENV/.prosperlabs-requirements"
else
  log "uv is in place"
fi
ln -sf "$UVENV/bin/uv" /usr/local/bin/uv
ln -sf "$UVENV/bin/uvx" /usr/local/bin/uvx

# uv uses the box's own Python, and never downloads one: Python builds come from outside the package mirrors.
cat > /etc/profile.d/prosperlabs-preset-base.sh <<'EOF_PROFILE'
# The base preset (ProsperLabs/compute-presets, boxes/base).
export UV_PYTHON_DOWNLOADS=never UV_PYTHON=python3
if [ -d /usr/local/cuda/bin ]; then export PATH="/usr/local/cuda/bin:$PATH"; fi
EOF_PROFILE

log "GPU: $(nvidia-smi -L 2>/dev/null | head -n 1 || echo 'none visible')"
log "$(python3 --version 2>&1); $(/usr/local/bin/uv --version 2>&1)"
log "done"
