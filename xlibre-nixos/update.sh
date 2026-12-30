#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")"

nix-update xlibre-xserver --version-regex 'xlibre-xserver-(.*)' --build
