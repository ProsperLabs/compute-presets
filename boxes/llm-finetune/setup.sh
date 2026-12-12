#!/bin/bash
# boxes/llm-finetune: PyTorch 2.15 with CUDA 13.2, transformers, peft, bitsandbytes, accelerate and datasets, for LoRA
# and QLoRA fine-tuning, in a virtual environment of its own.
#
# The Prosperlabs console runs this as root, last, once the box is ready (README.md, "How a box applies a preset"),
# with PRESET_NAME, PRESET_DIR (this folder), PRESET_ENVS (/data/envs, or /opt/prosperlabs/envs when /data is not
# mounted) and PRESET_LOG. Idempotent: the environment is made again only when requirements.txt changes.
set -euo pipefail
LOG="${PRESET_LOG:-/var/log/prosperlabs-preset.log}"
exec >>"$LOG" 2>&1
NAME=llm-finetune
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
  log "installing the environment into $VENV (several GB)"
  rm -rf "$VENV"
  mkdir -p "$ENVS"
  python3 -m venv "$VENV"
  "$VENV/bin/pip" install --quiet -r "$HERE/requirements.txt"
  echo "$want" > "$VENV/.prosperlabs-requirements"
else
  log "the environment is in place"
fi

# Models and datasets go to /data, which is kept between boxes (the console's own profile sets HF_HOME there too).
cat > "/etc/profile.d/prosperlabs-preset-$NAME.sh" <<EOF_PROFILE
# The llm-finetune preset (ProsperLabs/compute-presets, boxes/llm-finetune): . "\$LLM_FINETUNE_ENV/bin/activate" to use it.
export LLM_FINETUNE_ENV="$VENV"
EOF_PROFILE

# The GPU and the libraries, as Python sees them: a box where CUDA does not answer has not got this preset.
"$VENV/bin/python" - <<'PY'
import sys
import torch
print("torch", torch.__version__, "CUDA", torch.version.cuda, "available", torch.cuda.is_available())
if not torch.cuda.is_available():
    sys.exit("PyTorch sees no GPU: the driver may be older than CUDA 13.2 needs (580 or later)")
import accelerate, bitsandbytes, datasets, peft, transformers
print("transformers", transformers.__version__, "peft", peft.__version__, "bitsandbytes", bitsandbytes.__version__,
      "accelerate", accelerate.__version__, "datasets", datasets.__version__)
print("device", torch.cuda.get_device_name(0), "bf16", torch.cuda.is_bf16_supported())
PY
log "done"
