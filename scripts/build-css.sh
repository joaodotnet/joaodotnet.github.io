#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INPUT="$REPO_ROOT/src/JoaoDotNet.Blog/Styles/app.css"
OUTPUT="$REPO_ROOT/src/JoaoDotNet.Blog/wwwroot/css/app.css"

mkdir -p "$(dirname "$OUTPUT")"

if command -v tailwindcss >/dev/null 2>&1; then
    exec tailwindcss -i "$INPUT" -o "$OUTPUT" --minify
else
    exec npx -y --package=@tailwindcss/cli@4 sh -c '
        cli_bin="$(command -v tailwindcss)"
        cli_real="$(readlink -f "$cli_bin")"
        pkg_dir="$(dirname "$(dirname "$cli_real")")"
        node_modules_dir="$(dirname "$pkg_dir")"
        if [ "$(basename "$node_modules_dir")" = "@tailwindcss" ]; then
            node_modules_dir="$(dirname "$node_modules_dir")"
        fi
        NODE_PATH="$node_modules_dir${NODE_PATH:+:$NODE_PATH}" exec "$cli_bin" -i "$1" -o "$2" --minify
    ' _ "$INPUT" "$OUTPUT"
fi
