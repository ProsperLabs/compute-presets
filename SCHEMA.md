# preset.yaml

Each box preset's `boxes/<name>/preset.yaml` says what the preset is for and what it needs. The Prosperlabs console reads
it when it syncs this repository, and refuses a preset whose `preset.yaml` does not follow this page.

## The YAML the console reads

A strict subset of YAML, so that a file reads one way only:

- one `key: value` a line, at the start of the line; keys are lower case letters, digits and `_`;
- `#` starts a comment, on a line of its own or after a value and a space; a first line `---` is allowed;
- a value is plain text on one line, or quoted: `'…'` (two single quotes for one) or `"…"` (without backslashes). Quote
  text that holds `: ` or ` #`, or that starts with a quote, a bracket or another sign YAML gives a meaning;
- a list is `[a, b, c]` on one line;
- no anchors, aliases, tags, nesting or multi-line text; at most 80 lines.

## The keys

| Key | Required | What it holds |
|---|---|---|
| `title` | yes | A short name, one line of at most 60 characters: "PyTorch" |
| `purpose` | yes | What a box with it is for, one line of at most 300 characters |
| `class` | yes | The least machine class it needs: `small` (one GPU of up to 48 GB), `medium` (one GPU of up to 96 GB) or `large` (bigger, or several GPUs). A grant for a smaller class cannot start it; one for a larger class can |
| `min_gpu_memory_gb` | yes | The least GPU memory it needs, in whole GB, from 1 to 1024; at most 48 for `small` and 96 for `medium`. Verda's catalogue must have a machine of the class with this much in Finland |
| `volume_gb` | yes | The data volume it needs at `/data`, in whole GB, from 10 to 500. A grant's first box makes its volume this large (100 GB at least); a later box is refused when the grant's volume is smaller |
| `startup_minutes` | yes | How long its `setup.sh` usually takes, in whole minutes, from 1 to 60. `setup.sh` is stopped after three times as long, and 15 minutes more |
| `locations` | no | Where its boxes may start, as `[FIN-01, FIN-03]`: Finnish locations only. Left out: every Finnish location |
| `image` | no | A public image on `ghcr.io`, pinned by its digest: `ghcr.io/owner/name@sha256:` and 64 hex characters. The console checks it and records it; the first presets use none |

Any other key is refused.

## An example

```yaml
# boxes/pytorch: PyTorch on the GPU, in an environment of its own under /data/envs.
title: PyTorch
purpose: PyTorch 2.15 with CUDA 13.2, torchvision and NumPy, in a virtual environment of its own under /data/envs/pytorch.
class: small
# CUDA 13 does not run on a V100 (Volta): at least 24 GB leaves the console's V100 boxes out.
min_gpu_memory_gb: 24
volume_gb: 100
startup_minutes: 10
```

## Beside it

- `setup.sh`: bash, at most 32 kB, run as root after the console's own start-up script (README.md says what it may and
  may not do).
- `requirements.txt`, with every package as `name==version` (PyTorch's own index by `--extra-index-url`), or
  `environment.yml` with `channels` (`conda-forge`, `nvidia`, `pytorch`, `bioconda`) and every dependency as
  `name=version`, its `pip:` list pinned the same way. One of the two, not both.
- `README.md`: optional, how to use it.

A preset folder holds at most 16 text files of at most 64 kB each, with no subfolder and no link.
