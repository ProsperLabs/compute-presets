# Hosted tools

Presets of the Prosperlabs hosted tools: questionnaires and apps that run as isolated containers on DigitalOcean, each
at its own address, `<name>.prosperlabs.ai` (decisions R145 and R146). Each is a folder, `tools/<name>/`, with a
`tool.yaml` ([SCHEMA.md](../SCHEMA.md), "tool.yaml") and at most three files beside it.

## How a version reaches a running tool

1. **A pull request** adds or changes a tool preset, and needs one approving review, as a box preset does.
2. **The console's checks.** The console reads `tools/` at the same commit as `boxes/`, each night and when an
   administrator presses "Sync now". A version that passes is offered on Administration → Hosted tools, under "Run a
   tool from a preset". One that fails is not offered, and the page says why. A preset removed from `main` is offered no
   more.
3. **The first start is an administrator's click,** confirmed first: the console records the address, puts the image on
   the host's allow-list by its digest, starts the container, waits for its certificate, and calls the tool "running"
   only when its health path answers.
4. **A merged update** of a running tool, a new digest or new limits, is applied by the console once its checks pass.
   The version before it is kept, and an administrator can roll back to it with one click. Both are in the audit log.
   The server of a reader study is the exception: it keeps its version until an administrator lets the new one in on the
   study's own page.

## Where it runs

- **`host: shared`:** the one tools host, beside the other tools, each in its own container, network and volume, with
  CPU and memory limits and no capabilities.
- **`host: own`:** a droplet of its own, of a small size, in Amsterdam. The console makes it only after an
  administrator's confirmation, tags it, and changes or deletes only the droplets it made. All of the console's
  droplets together cost at most USD 50 a month; above that the console refuses until an administrator raises the cap.

## What a tool preset never holds

A secret, a token, a password or a key, and personal information: this repository is public. A tool's secret settings
are named in `tool.yaml` (`secrets`), and their values are entered in the console, which keeps them sealed.

The images are private, on `ghcr.io/prosperlabs`, built and pushed from their own repositories. A preset names one by
its digest; the tools host pulls it with a read-only token the console hands it.
