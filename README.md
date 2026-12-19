# Prosperlabs compute presets

Recipes for the GPU boxes the Prosperlabs console makes at Verda: what a box is for, the machine it needs, and a pinned
set-up that the box runs after the console's own start-up. A member chooses a preset when they ask for compute, or when
they start a box, in the console or through their own Claude.

**This repository is public.** Anyone on the internet can read it. It holds recipes only: never data, never a secret, a
token, a password or a key, and never personal information. The console's checks refuse a preset that holds any of these.

```
boxes/<name>/preset.yaml        what it is for, its machine class and least GPU memory, its volume and start-up time
boxes/<name>/setup.sh           its set-up: bash, run as root on the box after the console's own start-up script
boxes/<name>/requirements.txt   its pinned packages (or environment.yml, for conda)
boxes/<name>/README.md          optional: how to use it
tools/<name>/tool.yaml          a hosted tool on DigitalOcean: its image by digest, limits, host, data class (tools/README.md)
SCHEMA.md                       preset.yaml and tool.yaml, key by key
```

The first presets: `base` (CUDA, Python and uv, nothing else), `pytorch`, `llm-finetune` and `transcription` (the
console's Transcription boxes' environment).
The first tool preset, `example-questionnaire`, is a placeholder questionnaire on the shared tools host. `example-own` is
the same questionnaire on a small droplet of its own, to try the console's own droplets and their cap.

## How a version reaches a box

1. **A pull request** adds or changes a preset. Members, their own Claude and the platform's agents may open one.
2. **One review.** `main` is protected: a pull request needs one approving review before it is merged.
3. **The console's checks.** Each night, and when an administrator presses "Sync now" (Administration → Compute grants →
   Presets), the console reads `main` as one tarball at one commit and checks every preset under `boxes/`. A version
   that passes is offered at once. One that fails is not offered: the page says why, the administrators are told once,
   and the version before it stays offered. A preset removed from `main` is no longer offered.
4. **A version is its files.** The console records each version with the commit it was first seen at and a checksum of
   its folder's files. A commit that changes nothing in a preset's folder makes no new version of it.
5. **A grant keeps its version.** A grant's boxes start with the version the grant started with, so a run can be done
   again; a later box on the same grant may take the newest version instead.

## How a box applies a preset

The console's own start-up script runs first and stays the console's: the member's SSH keys, the data volume at `/data`,
the idle watchdog, and "ready". The box holds no credential. Then, as its last step, the box:

1. downloads this repository's tarball at the recorded commit, from GitHub's public address;
2. checks its SHA-256 against the one the console wrote into the script, before it extracts anything;
3. extracts `boxes/<name>/` alone, and checks its files' checksum again;
4. runs `setup.sh` as root, in a clean environment, logging to `/var/log/prosperlabs-preset.log`.

`setup.sh` gets three times the preset's `startup_minutes`, and 15 minutes more; then it is stopped. A failed check or a
failed set-up leaves the box ready and working without the preset: the console is told "the preset could not be
applied", and the grant's page shows it, with the step that failed.

`setup.sh` runs in its own folder, with these variables and no others but `PATH`, `HOME`, `LANG` and
`DEBIAN_FRONTEND`:

| Variable | What it holds |
|---|---|
| `PRESET_NAME` | the preset's name, as its folder's |
| `PRESET_DIR` | its folder on the box, with its files |
| `PRESET_ENVS` | where environments go: `/data/envs` on the data volume, kept between boxes; `/opt/prosperlabs/envs` when `/data` is not mounted |
| `PRESET_LOG` | `/var/log/prosperlabs-preset.log` |

## Proposing a preset

1. Make `boxes/<name>/`. The name is lower case letters, digits and hyphens, at most 40 characters.
2. Write `preset.yaml` ([SCHEMA.md](SCHEMA.md)), `setup.sh`, and a pinned `requirements.txt` or `environment.yml`. A
   `README.md` that says how to use it helps whoever starts a box with it.
3. Keep `setup.sh` idempotent: run twice, it changes nothing the second time. Install into `$PRESET_ENVS/<name>`, and
   make the environment again only when its requirements change (the four presets here keep a checksum of
   `requirements.txt` in the environment).
4. Open a pull request against `main`, saying what the preset is for and on which machine you tried it. Say plainly when
   it has not yet run on a Verda box.

## What the console's checks refuse

- **The schema:** a `preset.yaml` that is not the subset of YAML the console reads, misses a key, has a key it does not
  know, or has a value out of range ([SCHEMA.md](SCHEMA.md)).
- **The machine:** a class other than `small`, `medium` or `large`; a least GPU memory that does not fit the class; a
  class and memory that no machine of Verda's catalogue in Finland has, on the images the console's boxes run.
- **The place:** a location outside Finland (`FIN-01`, `FIN-02`, `FIN-03`).
- **An image** that is not a public image on `ghcr.io` pinned by its digest (`@sha256:…`): a tag is not enough.
- **`setup.sh`** larger than 32 kB; not starting with `#!/bin/bash` or `#!/usr/bin/env bash`; failing `bash -n`; any
  address that is not https on a package mirror; a download handed straight to a shell or an interpreter (`curl … | sh`)
  from outside the package mirrors; `git clone` and its like; reading or changing `.ssh`, SSH keys or the box's host keys;
  touching the console's own files on the box (`/etc/sprint`, `/var/lib/sprint`, `/run/sprint`, `sprint-watchdog`,
  `/var/lib/prosperlabs`).
- **The environment:** a package not pinned to one version (`name==1.2.3`; conda: `name=1.2.3`); an index or a direct
  address that is not a package mirror; `-r`, `-c`, `-e` and `--trusted-host`.
- **Every file:** what looks like a private key, a token, an API key or a password; an e-mail address, a telephone
  number, an IBAN, a citizen service number (BSN), a date of birth or a postcode with a house number. A preset folder
  holds at most 16 text files of at most 64 kB each, and no subfolder or link.

The package mirrors are: `pypi.org` and `files.pythonhosted.org`, `download.pytorch.org`, `pypi.nvidia.com`, Ubuntu's
archive (`archive.ubuntu.com` and its country mirrors, `security.ubuntu.com`, `ports.ubuntu.com`), NVIDIA's CUDA
repository (`developer.download.nvidia.com`), conda-forge's channel (`conda.anaconda.org`) and `ghcr.io`.

## Money

A box costs Verda's price an hour for its machine while it runs, and its data volume's storage, paid from the member's
compute grant in euros. A preset changes neither; its `startup_minutes` are time the box runs, and costs, before the work
starts.

## Licence

The presets are licensed under the Apache License, Version 2.0: see [LICENSE](LICENSE). A contribution merged into
`main` is licensed under the same terms.
