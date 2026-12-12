# LLM fine-tuning

PyTorch 2.15 with CUDA 13.2, transformers, peft, bitsandbytes, accelerate and datasets, for LoRA and QLoRA
fine-tuning, in a virtual environment of its own.

- **Machine:** a medium GPU of at least 40 GB, such as an A100 or an H100.
- **Where it goes:** `/data/envs/llm-finetune`, on the data volume, so the next box on the same grant finds it in place.
  Models and datasets are kept under `/data/cache/hf` (the console's own `HF_HOME`), which is kept between boxes too.
- **Use it:** `. "$LLM_FINETUNE_ENV/bin/activate"` after you log in.
- **flash-attn is left out.** Its wheels come from GitHub's releases, not from a package mirror, and building it from
  source on the box takes a long time; it has not yet been shown to build on the console's images. transformers uses
  PyTorch's own scaled dot-product attention instead (`attn_implementation="sdpa"`, its default), which runs fused
  attention kernels on an A100 or an H100. A pull request can add flash-attn once a run on a real box shows it builds.
- **Its check:** `setup.sh` ends by importing each library and asking PyTorch for the GPU. When PyTorch sees no GPU, the
  preset is reported as not applied.

Status: pinned to versions that installed together on a workstation on 12 December 2026; not yet run on a Verda box.
