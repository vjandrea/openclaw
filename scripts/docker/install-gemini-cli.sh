#!/usr/bin/env bash
set -euo pipefail

install -d -m 0755 /home/node/.npm-global
chown -R node:node /home/node/.npm-global
su node -c 'npm install -g @google/gemini-cli@latest'

gemini_bin="/home/node/.npm-global/bin/gemini"
chmod +x "$gemini_bin"
install -m 0755 "$gemini_bin" /usr/local/bin/gemini
