#!/bin/bash
set -e

# Install pre-commit hooks
if [ -f ".pre-commit-config.yaml" ]; then
  echo "=== Installing pre-commit hooks ==="
  pre-commit autoupdate
  pre-commit install --install-hooks
else
  echo "No .pre-commit-config.yaml found; skipping pre-commit install."
fi

