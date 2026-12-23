# Setup and Rebuild Steps

This documents the exact state of the laptop so it can be reproduced from a clean Windows 11 install.

## Software Versions

| Tool | Version | Install Method |
| :--- | :--- | :--- |
| Ollama | 0.40.25 | Windows installer (`C:\Users\<USER>\AppData\Local\Programs\Ollama\ollama.exe`) |
| OpenCode CLI | 2.6.5 | `winget install --id Anomaly.OpenCode -e` |
| Git | Git for Windows | `C:\Program Files\Git\cmd\git.exe` |
| Node.js | System install | `C:\Program Files\nodejs\node.exe` |
| Intel Arc driver | 32.0.101.8132 | Windows / Intel Graphics Software (2025-09-19) |

Ollama bundles its own `llama-server.exe` runner with Vulkan support internally. There is no separate `llama-server`, Docker, Open WebUI, or ComfyUI installation on this machine.

## Driver and Power Settings

1. In Intel Graphics Software, raise the Shared GPU Memory Override to 24 GB and reboot. Without this, Windows caps the Arc 140V at 18.0 GiB total (17.2 GiB available), which blocks `flint-1.1` and `qwen3.6:35b` from offloading cleanly.
2. In Windows Settings under System > Power, set Power mode to Best performance while plugged in (this machine also has Best performance on battery, overlay GUID `ded574b5-45a0-4f42-8737-46345c09c238`).

## Ollama User Environment Variables

Set these as persistent User environment variables and restart Ollama so the server picks them up:

```text
OLLAMA_CONTEXT_LENGTH=32768
OLLAMA_FLASH_ATTENTION=1
OLLAMA_IGPU_ENABLE=1
OLLAMA_KEEP_ALIVE=20m
OLLAMA_KV_CACHE_TYPE=q8_0
OLLAMA_MAX_LOADED_MODELS=1
OLLAMA_VULKAN=1
```

Why each one is set:

- `OLLAMA_VULKAN=1` and `OLLAMA_IGPU_ENABLE=1` force Ollama to use the Arc 140V iGPU over Vulkan instead of falling back to CPU.
- `OLLAMA_FLASH_ATTENTION=1` and `OLLAMA_KV_CACHE_TYPE=q8_0` keep 32K-64K KV caches small enough to stay on GPU.
- `OLLAMA_CONTEXT_LENGTH=32768` gives OpenCode enough room for its system prompt, tool schemas, and multi-file edits.
- `OLLAMA_KEEP_ALIVE=20m` avoids reloading 21-23 GB models (76-84s) every time I pause for 5 minutes to read code.
- `OLLAMA_MAX_LOADED_MODELS=1` prevents two models from fighting over unified RAM.

Ollama listens on `http://127.0.0.1:11434` by default.

## Installed Models

Pull models one at a time. Running two `ollama pull` commands in parallel throttled both down to 3-5 MB/s on my connection, whereas single pulls ran at 64-67 MB/s.

```powershell
ollama pull flint-1.1
ollama pull qwen3.6:35b
ollama pull mimo-v2.6:9b
ollama pull gemma4:12b
ollama pull qwen2.5-coder:14b
ollama pull qwen3.5:4b
ollama create qwen3.6:35b-64k -f ollama\Modelfile.qwen36-64k
```

Current inventory verified via `ollama list` and `GET /api/tags`:

| Tag | Short Digest | Size (Bytes / Decimal) | Arch / Params | Quant | Native Ctx | Capabilities |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `flint-1.1:latest` | `30fdf40783d2` | 24.17 GB | `flint` 39.8B | `Q4_K_M` | 262144 | completion, tools, thinking |
| `qwen3.6:35b` | `a7eb95c53bcf` | 22.62 GB | `qwen35moe` 35.5B | `Q4_K_M` | 262144 | completion, vision, tools, thinking |
| `qwen3.6:35b-64k` | `5f9851250a34` | shares blobs | `qwen35moe` 35.5B | `Q4_K_M` | 262144 (`num_ctx 65536`) | completion, vision, tools, thinking |
| `mimo-v2.6:9b` | `cc58eacf0e3e` | 6.55 GB | `qwen35` 9.0B | `Q4_K_M` | 262144 | completion, vision, tools, thinking |
| `gemma4:12b` | `6114515d63c1` | 8.02 GB | `gemma4` 11.9B | `Q4_K_M` | 262144 | completion, vision, audio, tools, thinking |
| `qwen2.5-coder:14b` | `9ec8897f747e` | 8.99 GB | `qwen2` 14.8B | `Q4_K_M` | 32768 | completion, tools, insert |
| `qwen3.5:4b` | `d8b0f5e9760c` | 3.32 GB | `qwen35` 4.2B | `Q4_K_M` | 262144 | completion, vision, tools, thinking |
| `gemma4-4b-abliterated:latest` | `2327a0c5ff7a` | 5.34 GB | `gemma4` 7.52B | `Q4_K_M` | 131072 | completion, tools |
| `gemma4-26b-abliterated:latest` | `f09a947fecbf` | 14.06 GB | `gemma4` 25.2B | `IQ4_XS` | 262144 | completion, tools |

`qwen3.6:35b-64k` uses `Modelfile.qwen36-64k` (`FROM qwen3.6:35b` plus `PARAMETER num_ctx 65536`), so it adds zero extra model weight storage on disk.

## OpenCode Configuration

Copy `opencode/opencode.json` to `C:\Users\<USER>\.config\opencode\opencode.json`.

Key settings in `opencode.json`:

- `baseURL` is `http://127.0.0.1:11434/v1` (avoid `localhost` on Windows).
- `timeout` is `false` so 76-84s cold model loads into Arc 140V never abort the first request.
- `agents.title.disabled` is `true` so OpenCode does not queue a parallel title-generation request ahead of Turn 1 on Ollama's single slot.
- `compatibility.reasoningField` is `"reasoning_content"` so OpenCode v2 parses reasoning blocks cleanly.
- `compaction` is `{ "auto": true, "buffer": 4096 }` so long sessions compact before hitting `num_ctx`.
- `model` is `"ollama/flint-1.1:latest"` (using the exact `:latest` tag prevents duplicate entries in `opencode models`).

## Sanity Checks

```powershell
# Confirm Ollama picked up 24.0 GiB Vulkan VRAM and 32768 context
Select-String -Path "$env:LOCALAPPDATA\Ollama\server.log" -Pattern "inference compute|OLLAMA_CONTEXT_LENGTH" | Select-Object -Last 4

# Confirm OpenCode config parses cleanly and lists local Ollama models
opencode debug config
opencode models | Select-String "^ollama/"

# Confirm GPU offload and context size while a model is loaded
ollama ps
```

In `server.log`, expect `library=Vulkan`, `description="Intel(R) Arc(TM) 140V GPU (16GB)"`, `total="24.0 GiB"`, and `available="23.2 GiB"`.
