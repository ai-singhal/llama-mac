#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
VENV_PY="$ROOT_DIR/.venv/bin/python"
MODEL_DIR="$ROOT_DIR/llama-3.2-3b-instruct-mlx-q4"

if [[ ! -x "$VENV_PY" ]]; then
  echo "Missing virtualenv at $ROOT_DIR/.venv" >&2
  exit 1
fi

if [[ ! -d "$MODEL_DIR" ]]; then
  echo "Missing MLX model at $MODEL_DIR" >&2
  exit 1
fi

PROMPT="${1:-Tell me what this model is and why it was quantized for MLX on Mac.}"
MAX_TOKENS="${MAX_TOKENS:-256}"
TEMP="${TEMP:-0.7}"
TOP_P="${TOP_P:-0.95}"
TOP_K="${TOP_K:-0}"
KV_BITS="${KV_BITS:-0}"
EXTRA_ARGS=()

if [[ "$KV_BITS" != "0" ]]; then
  EXTRA_ARGS+=(--kv-bits "$KV_BITS")
fi

exec "$VENV_PY" -m mlx_lm generate \
  --model "$MODEL_DIR" \
  --prompt "$PROMPT" \
  --max-tokens "$MAX_TOKENS" \
  --temp "$TEMP" \
  --top-p "$TOP_P" \
  --top-k "$TOP_K" \
  --verbose False \
  "${EXTRA_ARGS[@]}"
