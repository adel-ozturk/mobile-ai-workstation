# Changelog - Local AI Laptop Setup

All notable configuration, model, architecture, and documentation changes are recorded here.

## [Unreleased]

### 2026-12-23 - Local Whisper Setup (Dictation and File Transcription)

- Installed `Handy` `0.10.3` (`cjpais.Handy`, bundles `ggml-vulkan.dll` and Vulkan Runtime `1.4.370.0`) for offline push-to-talk speech-to-text dictation.
- Installed `FFmpeg` `9.1` (`Gyan.FFmpeg`), unpacked `whisper.cpp` `b5907` (`whisper-blas-bin-x64.zip`) into `C:\AI\whisper\Release\`, and downloaded `ggml-large-v3-turbo-q5_0.bin` (`547.45 MiB`).
- Added `Transcribe-Audio.ps1` wrapper supporting any FFmpeg-readable audio/video file, `.txt`/`.srt` output, language selection, and clipboard copy (verified on an 8.2s spoken clip: `503 ms` load, `~6.0s` per 30s encode pass, `573.40 MB` memory).
- Added `Transcribe-*.ps1` to workspace tracking, stop hook, and `publish-github.ps1`; updated `README.md` and `docs/setup.md`.

### 2026-12-23 - Model Cleanup

- Removed 5 superseded models (`qwen2.5-coder:14b`, `gemma4:12b`, `qwen3.5:4b`, `gemma4-26b-abliterated:latest`, `gemma4-4b-abliterated:latest`), freeing 37.00 GiB (down from 86.68 GiB to 49.68 GiB across the 4 kept tags).
- Deleted leftover `SETUP_PROMPT.txt` from `C:\AI`.
- Removed `gemma4:12b` from `opencode.json` and updated `README.md` and `docs/setup.md`.

### 2026-12-23 - Initial Laptop Setup and GitHub Sync (`v1.0`)

- Installed OpenCode CLI `2.6.5` via `winget` (`Anomaly.OpenCode`) to avoid blocked `.ps1` shims.
- Updated Ollama to `0.40.25`, enabled 24 GB Shared GPU Memory Override on the Intel Arc 140V (`24.0 GiB` total / `23.2 GiB` available via Vulkan), and set Windows 11 Power Mode to Best performance on AC and battery.
- Configured persistent Ollama User env vars: `OLLAMA_CONTEXT_LENGTH=32768`, `OLLAMA_KEEP_ALIVE=20m`, `OLLAMA_VULKAN=1`, `OLLAMA_IGPU_ENABLE=1`, `OLLAMA_FLASH_ATTENTION=1`, `OLLAMA_KV_CACHE_TYPE=q8_0`, `OLLAMA_MAX_LOADED_MODELS=1`.
- Benchmarked `flint-1.1:latest`, `qwen3.6:35b` (32K and 64K), `mimo-v2.6:9b`, and `gpt-oss:20b` on raw throughput and a 6-test multi-file OpenCode Node.js bug-fix task; removed superseded `gpt-oss:20b`.
- Created `Modelfile.qwen36-64k` (`qwen3.6:35b-64k`) for zero-extra-disk 64K context support.
- Configured `opencode.json` with `ollama/flint-1.1:latest` as default, disabled the parallel `title` agent, enabled `auto` compaction (`buffer: 4096`), set `reasoningField: "reasoning_content"`, and set `timeout: false`.
- Adapted workspace rules, `update-docs` skill, `hook-doc-sync.ps1`, `audit-secrets.ps1`, `publish-github.ps1`, and `verify-truth.ps1` for this laptop's lighter Ollama + OpenCode stack and privacy scrub rules, then wrote standalone docs (`README.md`, `docs/setup.md`, `docs/vram-notes.md`, `docs/troubleshooting.md`).
