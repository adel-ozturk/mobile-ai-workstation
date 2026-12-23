# VRAM, RAM, and Speed Notes

All numbers below were captured live on the Core Ultra 7 258V / Arc 140V with 31.55 GiB unified LPDDR5X-8533 RAM and the 24.0 GiB Shared GPU Memory Override enabled (`23.2 GiB` available to Vulkan).

## Hardware Ceilings

The two hard limits on this laptop are memory bandwidth (~136 GB/s shared across CPU and iGPU) and usable Vulkan VRAM (23.2 GiB inside 31.55 GiB total system RAM).

Token decode speed tracks active parameter bytes divided by memory bandwidth. Dense 24B-30B models read roughly 14-18 GB per generated token, which caps them under 10 tok/s on this chip. That is why sparse MoE models with 2.5B-3.0B active parameters dominate here: they carry 35B-40B total weights for coding quality while only streaming ~2-3B weights per token.

Models larger than ~23 GiB cannot fit in Vulkan VRAM without spilling layers to CPU or exceeding system RAM. `qwen4:35b-a3b` (34.44 GiB on Ollama's registry) is larger than the entire physical RAM on this laptop, and `mistral-5-nano` (49.38 GiB) or `qwen3-coder-next` (~52 GiB) are out of reach.

## Per-Model Memory Breakdown

Captured from `llama-server` startup logs and `ollama ps` (with `OLLAMA_FLASH_ATTENTION=1` and `OLLAMA_KV_CACHE_TYPE=q8_0`):

| Model | Context | Weights on Vulkan0 | KV / Recurrent / Extra Buffers | `ollama ps` Size | Offloaded Layers | Free System RAM |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `flint-1.1:latest` | 32768 | 21,875.24 MiB | 476.00 MiB KV + 46.48 MiB extra | 23 GB | 50/50 | 0.06 GiB |
| `qwen3.6:35b` | 32768 | 20,428.12 MiB | 340.00 MiB KV + 67.76 MiB RS + 64.00 MiB MTP KV + 275.48 MiB mmproj | 21 GB | 42/42 | 0.33 GiB |
| `qwen3.6:35b-64k` | 65536 | 20,428.12 MiB | 680.00 MiB KV (double the 32K KV) | 22 GB | 42/42 | 0.29 GiB |
| `mimo-v2.6:9b` | 32768 | ~5.8 GiB | small hybrid KV cache | 6.2 GB | 100% GPU | 11.39 GiB |

`flint-1.1:latest` sits right at the ceiling: 23.0 GiB out of 23.2 GiB available Vulkan VRAM. Pushing `flint-1.1` to 64K context would risk spilling layers onto CPU, which is why I kept it at 32K and made a separate `qwen3.6:35b-64k` alias instead.

`qwen3.6:35b` scales remarkably cheaply to 64K because its hybrid Gated DeltaNet architecture only applies full attention to every fourth layer. Going from 32K to 64K context only adds 340 MiB of `q8_0` KV cache (total 680 MiB KV), while keeping `42/42` layers on Vulkan0.

## Measured Timings

Measured with `think=false` on the raw API tests (2,540-2,544 token prompt + 160 token eval) and default settings inside OpenCode for the 6-test Node.js bug-fix task.

| Model | Context | Cold Load | Prefill | Decode | OpenCode Task |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `flint-1.1:latest` | 32768 | 76.59s | 265.48 tok/s (9.57s) | 19.40-21.32 tok/s | 6/6 pass in 177.7s |
| `qwen3.6:35b` | 32768 | 84.27s | 402.06 tok/s (6.33s) | 25-30.09 tok/s (MTP) | 6/6 pass in 217.2s |
| `qwen3.6:35b-64k` | 65536 | 79.64s | - | 27.87 tok/s (short prompt) | - |
| `mimo-v2.6:9b` | 32768 | 13.94s | 202.24 tok/s (12.58s) | 13.77 tok/s | 6/6 pass in 209.8s |
| `gpt-oss:20b` (removed) | 32768 | 34.50s | 32.05 tok/s | 12.50 tok/s | simple read/write pass |

Notes on `qwen3.6:35b` decode speed: Ollama loads its built-in Multi-Token Prediction (MTP) draft context (`draft_num_predict=2`). In the `llama-server` logs during the OpenCode run, draft acceptance reached 89-98% (mean 2.79-2.95 tokens accepted per step), which is how it beats `flint-1.1` on raw decode speed even though `flint-1.1` has fewer active parameters.

Even though `qwen3.6:35b` decoded faster per token, `flint-1.1` finished the multi-file bug-fix faster (177.7s vs 217.2s) because it reasoned more concisely and hit the exact edit in fewer wasted turns.

## Practical Trade-Offs

- When running `flint-1.1` or `qwen3.6:35b`, close heavy browser tabs and apps first. Both leave under 0.35 GiB of free physical RAM while loaded, so background memory spikes push Windows into SSD paging.
- The 76-84s cold load hurts only once per session because `OLLAMA_KEEP_ALIVE=20m`. Warm tool-call turns inside OpenCode took 3.5-14s on both MoE models thanks to prompt caching.
- `mimo-v2.6:9b` is the practical daily choice when multitasking: 13.94s load, 6.2 GB VRAM, 11.39 GiB free RAM, vision support, and it still passed 6/6 on the same multi-file bug-fix task.
