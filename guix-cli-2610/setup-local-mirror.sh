#!/usr/bin/env bash
# setup local-mirrors folder and mirror-clone my guix-packages repo - will be included in channels
set -xeuo pipefail
mkdir -p ~/local-mirrors
cd ~/local-mirrors
git clone --mirror https://github.com/hpaluch/guix-packages.git
exit 0
