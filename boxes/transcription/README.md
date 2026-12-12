# Transcription

ffmpeg and faster-whisper with its CUDA libraries: the same environment as the Prosperlabs console's Transcription
boxes, which transcribe a meeting's recording with Whisper large-v3.

- **Machine:** a small GPU of at least 16 GB, such as the V100 the Transcription boxes run on.
- **The packages:** `requirements.txt` is the console's own list, package for package, as it worked on a real box on
  7 December 2026 (the image 24.04.cuda12.9-v100, Python 3.12, driver 580). Change a version only after a run on a real
  box.
- **Where it goes:** `/data/envs/transcription`. Activating it, `. "$TRANSCRIPTION_ENV/bin/activate"`, also sets
  `LD_LIBRARY_PATH` to the CUDA wheels' libraries, so that ctranslate2 finds cuBLAS.
- **As the console runs Whisper:** convert each audio track to 16 kHz mono first
  (`ffmpeg -i in.m4a -map 0:a:0 -vn -ac 1 -ar 16000 -c:a pcm_s16le track.wav`), then
  `WhisperModel('large-v3', device='cuda', compute_type='float16')` with `vad_filter=True` and
  `condition_on_previous_text=False`. The model downloads on first use into `/data/cache/hf`.
- **Data:** a box on a compute grant takes public, synthetic or consortium-internal data only. A recording of a meeting
  holds people's voices, which is personal data: transcribe meetings through the console's own Minutes, which has its
  own rules for recordings, not on a grant's box.
