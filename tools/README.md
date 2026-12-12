# Hosted tools

This folder is for presets of the Prosperlabs hosted tools: questionnaires and apps that run as isolated containers on
a DigitalOcean droplet, each at its own address under prosperlabs.ai (decision R145). They come with slice P2, and until
then the folder stays empty: the console reads nothing here.

In P2 each tool will be `tools/<name>/tool.yaml`: its image (private on GHCR, pinned by digest), port, CPU and memory,
volume, read-only root, address name, data class, keeping and backups, and who may see it. Its first start stays an
administrator's click; a merged update of a running tool is applied after the console's checks, with a one-click
rollback.
