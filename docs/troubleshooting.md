# Troubleshooting and Real Quirks

Things that actually broke or behaved strangely while setting up this laptop, and what fixed them.

## `npm.ps1` Blocked by ExecutionPolicy

Windows ships with PowerShell ExecutionPolicy set to `Undefined` (effectively Restricted), so running `npm` fails with `PSSecurityException` (`UnauthorizedAccess`). I installed OpenCode via `winget install --id Anomaly.OpenCode -e` to get a native `opencode.exe` binary instead of fighting `.ps1` shims.

## `ollama launch opencode --config` Fails Non-Interactively

Running `ollama launch opencode --config --model <name> -y` from a non-interactive shell errors with `model selection requires an interactive terminal; use --model to run in headless mode`. Writing `C:\Users\<USER>\.config\opencode\opencode.json` directly against OpenCode v2's `providers` schema (note plural `providers`, since singular `provider` is deprecated in the v2 schema) works without the wizard.

## OpenCode Hangs if Ollama Is Not Running

OpenCode v2 spawns `serve --stdio --port 0` when running `opencode run`. When Ollama was stopped, OpenCode logged `ECONNREFUSED http://127.0.0.1:11434/api/tags` and stalled. Make sure Ollama is listening on `127.0.0.1:11434` before starting OpenCode, and use `127.0.0.1` instead of `localhost` on Windows to avoid IPv6 lookup delays.

## OpenCode `title` Agent Stalling Turn 1

By default, OpenCode fires a parallel `title` agent request to name the session. With `OLLAMA_MAX_LOADED_MODELS=1` and single-slot `llama-server` (`-np 1`), that title request queued ahead of Turn 1 and spent roughly 45 seconds generating thinking tokens just to write a short title. Setting `"agents": { "title": { "disabled": true } }` in `opencode.json` removed the stall.

## Cold Model Loads Timing Out Requests

Swapping from `qwen3.6:35b` to `flint-1.1` takes over 76 seconds on this laptop. A 120-second client timeout aborted the first request mid-load (`499` in Ollama logs). Setting `"timeout": false` on the `ollama` provider in `opencode.json` keeps OpenCode waiting until the model finishes loading.

## `ollama ps` Shows `1%/99% CPU/GPU` on `flint-1.1`

`ollama ps` reports `1%/99% CPU/GPU` for `flint-1.1:latest` even though all compute layers are on the GPU. Checking the `llama-server` startup log confirms `offloaded 50/50 layers to GPU` with `21,875.24 MiB` on `Vulkan0`. The remaining 1% is small host-mapped metadata buffers.

## `qwen3.6:35b` Ignores 64K Context Without a Modelfile

Setting `limit.context: 65536` in `opencode.json` does not change Ollama's runtime `num_ctx` over `/v1/chat/completions`; Ollama still allocates `OLLAMA_CONTEXT_LENGTH` (`32768`). I created `Modelfile.qwen36-64k` with `FROM qwen3.6:35b` and `PARAMETER num_ctx 65536`, then registered `qwen3.6:35b-64k` so it shares the same weight blobs on disk and actually loads with 65536 context.

## `preserve_reasoning kwarg: not supported by template`

`llama-server` logs that warning when loading `qwen3.6:35b`. It still emits reasoning cleanly through Ollama's `qwen3.5` parser, and setting `"compatibility": { "reasoningField": "reasoning_content" }` in `opencode.json` keeps OpenCode v2 parsing reasoning blocks properly.

## Duplicate `flint-1.1` Entry in `opencode models`

Listing `"flint-1.1"` without `:latest` in `opencode.json` caused `opencode models` to show both `ollama/flint-1.1` and `ollama/flint-1.1:latest` from discovery. Changing the key and default `"model"` to `"flint-1.1:latest"` removed the duplicate.

## Parallel `ollama pull` Throttling

Pulling `qwen3.6:35b` and `mimo-v2.6:9b` at the same time dropped both downloads to 3-5 MB/s. Cancelling one and pulling sequentially restored full speed (64-67 MB/s).

## WMI Reports 2 GiB VRAM for Arc 140V

`Win32_VideoController.AdapterRAM` reports `2147479552` (2 GiB) for the Arc 140V regardless of the Shared GPU Memory Override. Check `%LOCALAPPDATA%\Ollama\server.log` for the `inference compute` line instead (`total="24.0 GiB" available="23.2 GiB"`).
