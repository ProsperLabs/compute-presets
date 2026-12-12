# Base

CUDA and Python 3 as the box's image has them, and [uv](https://docs.astral.sh/uv/), nothing else: a clean start for
work that brings its own environment.

- **Machine:** a small GPU of at least 16 GB, such as a V100. It runs on every machine the console offers.
- **What it installs:** Ubuntu's `python3-venv` and `python3-pip`; uv 0.13.10 from PyPI in its own environment, under
  `$PRESET_ENVS/uv`, with `uv` and `uvx` in `/usr/local/bin`.
- **uv and Python:** uv uses the box's own Python 3 (`UV_PYTHON=python3`) and never downloads one
  (`UV_PYTHON_DOWNLOADS=never`): Python builds come from outside the package mirrors.
- **Use it:** `uv venv /data/work/.venv && . /data/work/.venv/bin/activate && uv pip install -r requirements.txt`.
  Work under `/data`: everything else goes at every park.

Status: pinned to versions that installed together on a workstation on 12 December 2026; not yet run on a Verda box.
