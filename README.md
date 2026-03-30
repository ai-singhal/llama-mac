# Llama 3.2 3B on Mac with MLX

Local Apple Silicon setup for running Meta Llama 3.2 3B Instruct with `mlx-lm`.

This repository does not include model weights. The generated MLX model and local Python environment are intentionally excluded from Git so the repo stays small and can be published on GitHub normally.

## What this repo contains

- `run_llama_mlx.sh`: simple local inference entrypoint
- `README.md`: setup and usage instructions

## Requirements

- Apple Silicon Mac
- Python 3.11+
- Hugging Face access to `meta-llama/Llama-3.2-3B-Instruct`

## Setup

Create a local virtualenv and install the MLX runtime:

```bash
python3 -m venv .venv
.venv/bin/pip install -U mlx-lm huggingface_hub
```

Download the original Hugging Face checkpoint locally:

```bash
.venv/bin/python - <<'PY'
from huggingface_hub import snapshot_download
snapshot_download(
    repo_id="meta-llama/Llama-3.2-3B-Instruct",
    local_dir="llama-3.2-3b-instruct",
)
PY
```

Convert it to an MLX 4-bit model for Apple Silicon:

```bash
.venv/bin/python -m mlx_lm convert \
  --hf-path llama-3.2-3b-instruct \
  --mlx-path llama-3.2-3b-instruct-mlx-q4 \
  -q \
  --q-bits 4
```

## Run inference

```bash
./run_llama_mlx.sh "Explain transformers in plain English."
```

## Tuning

You can tune inference through environment variables:

```bash
MAX_TOKENS=128 TEMP=0.2 TOP_P=0.9 ./run_llama_mlx.sh "Summarize this codebase."
```

```bash
KV_BITS=4 MAX_TOKENS=512 ./run_llama_mlx.sh "Write a detailed outline."
```

## Parameter guide

- `MAX_TOKENS`: lower is faster.
- `TEMP`: lower is more deterministic and usually better for utility tasks.
- `TOP_P`: lower reduces diversity.
- `TOP_K`: small positive values can slightly constrain sampling.
- `KV_BITS`: set `4` to reduce KV-cache memory use on longer prompts.

Recommended starting points:

- Fast interactive use: `MAX_TOKENS=128 TEMP=0.2 TOP_P=0.9`
- Longer prompts on smaller-memory Macs: add `KV_BITS=4`
- More creative output: `MAX_TOKENS=256 TEMP=0.7 TOP_P=0.95`

## Notes

- The original Hugging Face model is much larger than the MLX 4-bit version.
- The MLX 4-bit model is the practical format to run locally on Apple Silicon.
- Do not commit `.venv` or model directories to GitHub unless you explicitly want Git LFS or release assets.
