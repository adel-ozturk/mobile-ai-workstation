# Mobile AI Workstation

[![CI](https://github.com/adel-ozturk/mobile-ai-workstation/actions/workflows/ci.yml/badge.svg)](https://github.com/adel-ozturk/mobile-ai-workstation/actions/workflows/ci.yml)

This repo tracks my local AI coding-agent and offline speech-to-text setup on a Windows 11 Lunar Lake laptop. I run Ollama 0.40.25 with Vulkan acceleration on the Intel Arc 140V integrated GPU, OpenCode CLI 2.6.5 for coding agents, and local Whisper (`Handy` 0.10.3 + `whisper.cpp` b5907) for push-to-talk dictation and file transcription.

## Hardware

| Component | Spec |
| :--- | :--- |
| Laptop | Lenovo 83HM, Windows 11 Education (build 26300) |
| CPU | Intel Core Ultra 7 258V (8 cores, 8 threads) |
| RAM | 31.55 GiB LPDDR5X-8533 unified memory |
| GPU | Intel Arc 140V iGPU, driver `32.0.101.8132` (2025-09-19) |
| NPU | Intel AI Boost (unused by Ollama) |
| Vulkan VRAM cap | 24.0 GiB total / 23.2 GiB available (Shared GPU Memory Override) |
| Power mode | Best performance on AC and battery |

The default Windows shared GPU memory cap was 18.0 GiB total (17.2 GiB available). Raising the override to 24 GB in Intel Graphics Software is what lets 35B-40B sparse MoE models fit on the GPU with 32K-64K context.

## Headline Benchmarks

I measured these directly on this laptop on 2026-12-23 using Ollama's API (2,540-token prompt prefill plus generation) and a real multi-file OpenCode debugging task (run `node test.js`, read `evaluator.js` and `tokenizer.js`, fix two bugs without editing `test.js`, and re-run `node test.js`).

| Model | Total / Active Params | Context | GPU Memory | Prefill | Decode | OpenCode 6-Test Fix | Free RAM |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `flint-1.1:latest` | 39.8B / ~2.5B MoE | 32K | 23 GB (50/50 layers) | 265.48 tok/s | 19.40-21.32 tok/s | 6/6 pass in 177.7s | 0.06 GiB |
| `qwen3.6:35b` | 35.5B / ~3.0B MoE | 32K | 21 GB (42/42 layers) | 402.06 tok/s | 25-30.09 tok/s | 6/6 pass in 217.2s | 0.33 GiB |
| `qwen3.6:35b-64k` | 35.5B / ~3.0B MoE | 64K | 22 GB (42/42 layers) | - | 27.87 tok/s | - | 0.29 GiB |
| `mimo-v2.6:9b` | 9.0B dense | 32K | 6.2 GB (100% GPU) | 202.24 tok/s | 13.77 tok/s | 6/6 pass in 209.8s | 11.39 GiB |

Earlier I also tested and removed `gpt-oss:20b` (12.5 tok/s), `qwen2.5-coder:14b` (9.97 tok/s), `gemma4:12b` (17.57 tok/s), and `qwen3.5:4b` to keep disk usage down to 49.68 GiB.

The trade-off with the 35B-40B MoE models is memory pressure: while `flint-1.1:latest` is loaded, Windows has almost zero free physical RAM left (0.06 GiB). I switch to `mimo-v2.6:9b` whenever I need heavy apps or browser tabs open alongside the agent.

## Repo Layout

```text
README.md
CHANGELOG.md
docs/
  setup.md              # rebuild steps, env vars, pinned models, checks
  vram-notes.md         # memory breakdown, bandwidth math, trade-offs
  troubleshooting.md    # real issues hit on Windows + Arc 140V + OpenCode
ollama/
  Modelfile.qwen36-64k  # 64K context alias sharing qwen3.6:35b weights
opencode/
  opencode.json         # OpenCode v2 config pointing at 127.0.0.1:11434/v1
scripts/
  Transcribe-Audio.ps1  # FFmpeg + whisper.cpp file transcription wrapper
```

## Quick Start

Start Ollama (or let the tray app run in the background), then launch OpenCode inside any project directory:

```powershell
opencode
```

`ollama/flint-1.1:latest` is the default model. Use `/models` inside OpenCode to switch:

- `ollama/flint-1.1:latest` for multi-file debugging and edits (32K context, no vision).
- `ollama/qwen3.6:35b` or `ollama/qwen3.6:35b-64k` for faster decode, 64K context, or image inputs.
- `ollama/mimo-v2.6:9b` for fast cold starts (13.94s), vision, and leaving 11+ GiB RAM free.

For offline speech-to-text, launch **Handy** from the Start Menu for system-wide push-to-talk dictation (uses `ggml-vulkan.dll` on the Arc 140V), or transcribe any audio/video file from PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Transcribe-Audio.ps1 -InputFile "meeting.m4a" -Srt -Clipboard
```

More detail is in [docs/setup.md](docs/setup.md), [docs/vram-notes.md](docs/vram-notes.md), and [docs/troubleshooting.md](docs/troubleshooting.md).

## License

[MIT](LICENSE)
