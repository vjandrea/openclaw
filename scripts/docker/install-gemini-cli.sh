#!/usr/bin/env bash
set -euo pipefail

install -d -m 0755 /home/node/.npm-global
install -d -m 0755 /tmp/npm-cache
chown -R node:node /home/node/.npm-global
chown -R node:node /tmp/npm-cache
su node -c 'NPM_CONFIG_CACHE=/tmp/npm-cache npm install -g --no-fund --no-update-notifier @google/gemini-cli@latest'

gemini_bin="/home/node/.npm-global/bin/gemini"
chmod +x "$gemini_bin"
install -m 0755 "$gemini_bin" /usr/local/bin/gemini

# Drop installer caches so the runtime image does not keep npm tarballs.
rm -rf /tmp/npm-cache /home/node/.npm/_cacache /home/node/.npm/_logs
