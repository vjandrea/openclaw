#!/usr/bin/env bash
set -euo pipefail

mkdir -p /home/node/.config/wacli
chown -R node:node /home/node/.config/wacli
ln -sfn /home/node/.config/wacli /home/node/.wacli
chown -h node:node /home/node/.wacli
