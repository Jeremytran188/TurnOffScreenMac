#!/bin/bash
set -euo pipefail

cd -- "$(dirname "$0")"
bash ./build.sh
echo "Opening Turn Off Screen..."
open "$PWD/build/Turn Off Screen.app"
