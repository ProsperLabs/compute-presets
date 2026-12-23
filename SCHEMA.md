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

# tool.yaml

Each hosted tool's `tools/<name>/tool.yaml` says what runs, where, with what limits and with which data (decisions R145
and R146). It is read as `preset.yaml` is, in the same subset of YAML (above). The console refuses a tool preset whose
`tool.yaml` does not follow this section, and says why on Administration → Hosted tools.

## The name

The folder's name is the tool's address: `tools/survey-2027/` runs at `survey-2027.prosperlabs.ai`. It is 1 to 32 lower
case letters, digits and single hyphens, starting and ending with a letter or digit. The console refuses a name the zone
keeps for itself (`www`, `console`, `mail`, `staging` and the others it protects), the names it keeps for tools
(`tools`, `agent`, `api` and the others on its list), and any name starting with `tools-agent-`.

## The keys

| Key | Required | What it holds |
|---|---|---|
| `title` | yes | A short name, one line of at most 60 characters |
| `purpose` | yes | What it is for, one line of at most 300 characters |
| `image` | yes | A private image of the organisation on GitHub's registry, pinned by its digest alone: `ghcr.io/prosperlabs/<name>@sha256:` and 64 hex characters. A tag is never enough, not even beside the digest. The console puts the image on its host's allow-list by this digest |
| `port` | yes | The port it serves HTTP on inside its container, from 1 to 65535 |
| `health` | yes | The path that answers 2xx while it is healthy, such as `/healthz`: absolute, without a query. The tool is "running" only when this answers through its public address |
| `cpu` | yes | Its CPU limit: `0.25`, `0.5` or `1` on the shared tools host; `0.25`, `0.5`, `1` or `2` on a droplet of its own, at most the droplet's CPUs |
| `memory_mb` | yes | Its memory limit in MB: `128`, `256`, `512` or `1024` on the shared tools host; also `2048` or `3072` on a droplet of its own, leaving 512 MB of the droplet for the host itself |
| `volume` | yes | Where its own volume is mounted inside the container, such as `/data` |
| `read_only_root` | no | `true` or `false`: whether its root filesystem is read-only (`/tmp` is then a small tmpfs). Left out: `true` |
| `visibility` | yes | Who may see it: `public` (anyone who has the address) or `sign-in` (whoever the tool's own sign-in lets in; the tools host adds none) |
| `host` | yes | `shared` (the one tools host, beside the other tools, each in its own container and network) or `own` (a droplet of its own, which the console makes in Amsterdam, `ams3`) |
| `size` | for `own` | The droplet's size: `s-1vcpu-1gb`, `s-1vcpu-2gb`, `s-2vcpu-2gb` or `s-2vcpu-4gb`. All the console's droplets together cost at most USD 50 a month (R146) |
| `data_class` | yes | The data it holds: `P0` (public), `P1` (consortium-internal), `P2` (restricted), `P3` (personal administration) or `P4` (public or synthetic research data). `P5` (patient-derived) is refused: it never runs as a hosted tool. A `P3` tool starts only once the privacy officer's yes for that tool is recorded in the console |
| `keeping` | yes | How long its data is kept, one line of at most 300 characters: shown on the tool's page |
| `backups` | yes | How its data is backed up, or that it is not, one line of at most 300 characters: shown on the tool's page |
| `secrets` | no | The names of its secret settings, as `[API_TOKEN, SMTP_PASSWORD]`: at most 10, in capitals, digits and `_`. Only the names: an administrator enters each value in the console at the first start, and the console keeps it sealed |
| `fill_in` | no | A list of `address` and `name`: where `settings.env` has `{address}` or `{name}`, the console puts the tool's own address (`<name>.prosperlabs.ai`) or its name, so that one preset serves several tools. Left out, nothing is filled in |
| `privacy` | for a questionnaire | Its privacy line, shown to whoever answers, at most 1000 characters |
| `closes` | for a questionnaire | The last day it accepts answers, as `2027-06-30`: today or later, within three years. After that day the console offers this version no more |
| `intro` | no | A questionnaire's introduction, at most 2000 characters |

Any other key is refused. The tools host sets `ADMIN_TOKEN`, `DATA_DIR`, `HOST`, `PORT`, `NODE_OPTIONS`, `LD_PRELOAD`,
`QUESTIONNAIRE_DEFINITION` and `TOOLS_TOOL_ID` itself: a preset can set none of them, as a setting or as a secret.

## Beside it

- `settings.env`: optional, its settings that are not secret, one `NAME=value` a line (`#` starts a comment), at most
  40. Anyone can read them here, so a value that looks like a secret is refused. With `fill_in`, `{address}` and `{name}` stand
  for the tool's own.
- `questions.txt`: for a questionnaire run on the reviewed questionnaire image, its questions one a line, as the
  console's questionnaire form takes them: `text:`, `long text:`, `choice:`, `choices:` or `scale:` (`scale 0-10:`),
  with `*` after the kind for a question that must be answered, and options after `|`. With it, `privacy` and `closes`
  are required.
- `README.md`: optional, what it is and how to use it.

A tool preset holds these four files only, each a text file of at most 64 kB, with no subfolder and no link, and the
same scan for secrets and personal information as a box preset.

## An example

```yaml
# tools/example-questionnaire: a placeholder questionnaire.
title: Example questionnaire
purpose: A placeholder questionnaire of three questions, to show the shape of a tool preset and to try the path.
image: ghcr.io/prosperlabs/questionnaire@sha256:c7a344bba652f78f8d87704b2592b7fd241d37fed1fcf236565ef22e70817333
port: 8080
health: /healthz
cpu: 0.25
memory_mb: 128
volume: /data
visibility: public
host: shared
data_class: P1
keeping: The answers stay on the tool's own volume until an administrator removes the tool.
backups: None. The tools host keeps no copy, so export the answers from the tool's page before removing it.
privacy: A placeholder. The answers are read by the administrators of Prosperlabs only and removed with the tool.
closes: 2027-06-30
```
