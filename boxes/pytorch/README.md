# PyTorch

PyTorch 2.15 with CUDA 13.2, torchvision and NumPy, in a virtual environment of its own.

- **Machine:** a small GPU of at least 24 GB, such as an RTX 6000 Ada, or anything larger. CUDA 13 does not run on a
  V100 (Volta), so the console's 16 GB V100 boxes are left out.
- **Where it goes:** `/data/envs/pytorch`, on the data volume, so the next box on the same grant finds it in place and
  starts quickly. When `/data` is not mounted, `/opt/prosperlabs/envs/pytorch`, which goes at every park.
- **Use it:** `. "$PYTORCH_ENV/bin/activate"` after you log in, then `python -c 'import torch; print(torch.cuda.is_available())'`.
- **Its check:** `setup.sh` ends with a small sum on the GPU. When PyTorch sees no GPU, the preset is reported as not
  applied: the box's driver may be older than CUDA 13.2 needs (580 or later).

Status: pinned to versions that installed together on a workstation on 12 December 2026; not yet run on a Verda box.
