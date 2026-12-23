#!/usr/bin/env bash

set -euo pipefail

mode=${1:-""}

if [[ $mode != "fim" && $mode != "big-fim" && $mode != "default" ]]; then
    echo "Usage: <run_llama> <fim|big-fim|default>"
    exit 1
fi

fim_model="Qwen/Qwen2.5-Coder-3B-Instruct-GGUF"
fim_model="mradermacher/AceCoder-Qwen2.5-Coder-7B-Ins-V1.1-i1-GGUF"
fim_model="henrik3/sweep-next-edit-v2-7B-GGUF"
big_fim_model="ggml-org/Qwen3-Coder-30B-A3B-Instruct-Q8_0-GGUF"
default_model="unsloth/gemma-4-E2B-it-GGUF"
default_model="unsloth/Qwen4-35B-A3B-GGUF"

if [[ $mode == "fim" ]]; then
    model=$fim_model
elif [[ $mode == "big-fim" ]]; then
    model=$big_fim_model
elif [[ $mode == "default" ]]; then
    model=$default_model
fi

context_size=${2:-40960}
flash_attn=${LLAMA_SERVER_FLASH_ATTN:-off}

echo "Running LLM"
echo "Model: $model"
echo "Context size: $context_size"
echo "Flash attention: $flash_attn"

if [[ $mode == "fim" ]]; then
    echo "Running code autocompletion."""
    context_size=32768
    llama-server \
      --hf-repo "$model" \
      --temp 1.0 \
      --host 127.0.0.1 \
      --jinja \
      --port 8012 \
      -fa "$flash_attn" \
      --ctx-size "$context_size"
elif [[ $mode == "big-fim" ]]; then
    echo "Running BIG code autocompletion."""
    gpu_layers=8
    llama-server \
      --hf-repo "$model" \
      --temp 0.1 \
      --host 127.0.0.1 \
      --jinja \
      --port 8012 \
      -fa "$flash_attn" \
      -ub 1024 \
      -b 1024 \
      --ctx-size "$context_size" \
      --cache-reuse 256 \
      --gpu-layers $gpu_layers
else
    echo "Running default"
    gpu_layers=8
    llama-server \
      --hf-repo "$model" \
      --temp 1.0 \
      --host 127.0.0.1 \
      --jinja \
      --port 8012 \
      # -ngl 99 \
      # -fa "$flash_attn" \
      # -ub 1024 \
      # -b 1024 \
      # --ctx-size "$context_size" \
      # --gpu-layers "$gpu_layers" \
      # --cache-reuse 256
fi

