#!/usr/bin/env bash
set -euo pipefail

marker='node ALL=(ALL) NOPASSWD:ALL # openclaw-docker-homebrew'

cleanup_sudoers() {
  local tmp
  tmp="$(mktemp)"
  grep -vF "$marker" /etc/sudoers > "$tmp" || true
  cat "$tmp" > /etc/sudoers
  rm -f "$tmp"
}

trap cleanup_sudoers EXIT

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  sudo \
  build-essential \
  curl \
  file \
  git

printf '%s\n' "$marker" >> /etc/sudoers
su node -c 'NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
printf '\n%s\n' 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> /etc/profile

apt-get clean
rm -rf /home/linuxbrew/.cache/Homebrew /home/node/.cache/Homebrew /var/lib/apt/lists/* /var/cache/apt/archives/*

cleanup_sudoers
trap - EXIT
