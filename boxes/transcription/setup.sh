#!/bin/bash
# boxes/transcription: ffmpeg and faster-whisper with its CUDA libraries, the same environment as the Prosperlabs
# console's Transcription boxes (requirements.txt says which set, and when it was proven).
#
# The Prosperlabs console runs this as root, last, once the box is ready (README.md, "How a box applies a preset"),
# with PRESET_NAME, PRESET_DIR (this folder), PRESET_ENVS (/data/envs, or /opt/prosperlabs/envs when /data is not
# mounted) and PRESET_LOG. Idempotent: the environment is made again only when requirements.txt changes.
set -euo pipefail
LOG="${PRESET_LOG:-/var/log/prosperlabs-preset.log}"
exec >>"$LOG" 2>&1
NAME=transcription
log() { echo "[$NAME] $(date -u +%FT%TZ) $*"; }
HERE="$(cd "$(dirname "$0")" && pwd)"
ENVS="${PRESET_ENVS:-/opt/prosperlabs/envs}"
VENV="$ENVS/$NAME"
export DEBIAN_FRONTEND=noninteractive PIP_DISABLE_PIP_VERSION_CHECK=1 PIP_NO_INPUT=1
if mountpoint -q /data; then export PIP_CACHE_DIR=/data/cache/pip; fi

# Ubuntu's packages, as the Transcription box installs them. The image may still be updating itself as it starts:
# apt-get update gives up at once on its lists' lock, so it is tried again for up to ten minutes.
need=()
for p in ffmpeg python3-venv; do dpkg -s "$p" >/dev/null 2>&1 || need+=("$p"); done
if [ "${#need[@]}" -gt 0 ]; then
  log "installing ${need[*]}"
  for _ in $(seq 60); do apt-get -o DPkg::Lock::Timeout=600 update -qq && break; sleep 10; done
  apt-get -o DPkg::Lock::Timeout=600 install -y -qq "${need[@]}"
fi

# The environment, from requirements.txt: made again only when it changes, so a later box on the same /data is quick.
want="$(sha256sum "$HERE/requirements.txt" | cut -d' ' -f1)"
if [ "$(cat "$VENV/.prosperlabs-requirements" 2>/dev/null || true)" != "$want" ]; then
  log "installing the environment into $VENV"
  rm -rf "$VENV"
  mkdir -p "$ENVS"
  python3 -m venv "$VENV"
  "$VENV/bin/pip" install --quiet --no-cache-dir -r "$HERE/requirements.txt"
  echo "$want" > "$VENV/.prosperlabs-requirements"
else
  log "the environment is in place"
fi

# The CUDA wheels' libraries, as the Transcription box finds them: namespace packages, read from __path__. Activating the
# environment sets LD_LIBRARY_PATH to them, so that ctranslate2 loads cuBLAS from its wheel.
libs="$("$VENV/bin/python" -c 'import nvidia.cublas.lib, nvidia.cudnn.lib; print(":".join([*nvidia.cublas.lib.__path__, *nvidia.cudnn.lib.__path__]))')"
grep -q 'prosperlabs-preset-transcription' "$VENV/bin/activate" || cat >> "$VENV/bin/activate" <<EOF_ACTIVATE
# prosperlabs-preset-transcription: the CUDA wheels' libraries, for ctranslate2.
export LD_LIBRARY_PATH="$libs\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
EOF_ACTIVATE
cat > "/etc/profile.d/prosperlabs-preset-$NAME.sh" <<EOF_PROFILE
# The transcription preset (ProsperLabs/compute-presets, boxes/transcription): . "\$TRANSCRIPTION_ENV/bin/activate" to use it.
export TRANSCRIPTION_ENV="$VENV"
EOF_PROFILE

# The GPU, as ctranslate2 sees it.
LD_LIBRARY_PATH="$libs" "$VENV/bin/python" -c 'import ctranslate2, faster_whisper; print("faster-whisper", faster_whisper.__version__, "GPUs", ctranslate2.get_cuda_device_count())'
log "done"
