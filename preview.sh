#!/bin/sh

set -e

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

"$SCRIPT_DIR/build.sh"

cd "$SCRIPT_DIR/public"
python3 -m http.server 8000
