#!/usr/bin/env bash
set -euo pipefail
BENCH_DIR="${RUNNING_OCAML_BENCH_DIR:-$(cd "$(dirname "$0")" && pwd)}"
OUT="${RUNNING_OCAML_OUTPUT:-${BENCH_DIR}/large_alloc_churn-${RUNNING_OCAML_RUNTIME_NAME:-runtime}}"
dune build --root "${BENCH_DIR}" --profile release large_alloc_churn.exe
cp "${BENCH_DIR}/_build/default/large_alloc_churn.exe" "${OUT}"
chmod +x "${OUT}"
