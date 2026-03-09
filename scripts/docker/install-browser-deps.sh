#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${1:-}" ]]; then
  exit 0
fi

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  xvfb \
  poppler-utils \
  tesseract-ocr \
  tesseract-ocr-ita \
  ocrmypdf

mkdir -p /home/node/.cache/ms-playwright
PLAYWRIGHT_BROWSERS_PATH=/home/node/.cache/ms-playwright \
  node /app/node_modules/playwright-core/cli.js install --with-deps chromium
chown -R node:node /home/node/.cache/ms-playwright
