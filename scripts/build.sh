#!/bin/bash
set -euo pipefail
source_directory="${1:-$PWD/deepseek-harness-source}"
if [[ -e "$source_directory" ]]; then
  echo "Source directory already exists: $source_directory" >&2
  exit 1
fi
git clone https://github.com/deepseek-ai/deepseek-harness.git "$source_directory"
cd "$source_directory"
git checkout 9e7a0955611d0ce6ad198b8b750cbb90ee1d120b
pnpm install --frozen-lockfile
pnpm run package:desktop:mac:x64:unsigned
