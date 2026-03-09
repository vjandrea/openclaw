#!/usr/bin/env bash
set -euo pipefail

: "${GOGCLI_REF:?}"
: "${WACLI_VERSION:?}"
: "${GO_VERSION:?}"

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  git \
  make \
  ca-certificates

curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" -o /tmp/go.tgz
tar -C /usr/local -xzf /tmp/go.tgz
git clone https://github.com/steipete/gogcli.git /tmp/gogcli

export PATH="/usr/local/go/bin:${PATH}"
export GOTOOLCHAIN=local

cd /tmp/gogcli
git checkout "${GOGCLI_REF}"
make
install -m 0755 ./bin/gog /usr/local/bin/gog
GOBIN=/usr/local/bin go install github.com/steipete/wacli/cmd/wacli@"${WACLI_VERSION}"

mkdir -p /home/node/go/bin
ln -sf /usr/local/bin/wacli /home/node/go/bin/wacli
chown -R node:node /home/node/go

rm -rf /tmp/gogcli /tmp/go.tgz /usr/local/go
apt-get purge -y git make
apt-get autoremove -y
rm -rf /var/lib/apt/lists/* /root/go
