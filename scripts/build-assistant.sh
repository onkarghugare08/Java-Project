#!/usr/bin/env bash
# Builds the AI incident assistant's Lambda package into assistant/build (needs Python with pip).
# Run before "terraform apply" in infra/monitoring whenever assistant/ or docs/runbook.md changes.
set -euo pipefail
cd "$(dirname "$0")/../assistant"
rm -rf build
# Wheels for Lambda (Linux, ARM, Python 3.13), whatever this machine is.
python -m pip install --quiet --disable-pip-version-check --no-compile --only-binary=:all: \
    --platform manylinux2014_aarch64 --platform manylinux_2_28_aarch64 \
    --implementation cp --python-version 3.13 \
    --target build -r requirements.txt
cp handler.py ../docs/runbook.md build/
echo "Built assistant/build ($(du -sh build | cut -f1))"
