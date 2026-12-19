#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INPUT="$REPO_ROOT/src/JoaoDotNet.Blog/Styles/app.css"
OUTPUT="$REPO_ROOT/src/JoaoDotNet.Blog/wwwroot/css/app.css"
TAILWIND_CLI_PKG="@tailwindcss/cli@4.3.5"

mkdir -p "$(dirname "$OUTPUT")"

if command -v tailwindcss >/dev/null 2>&1; then
    tw_help="$(tailwindcss --help 2>&1 || true)"
    if [[ "$tw_help" == *"tailwindcss v4."* ]]; then
        exec tailwindcss -i "$INPUT" -o "$OUTPUT" --minify
    fi
fi

exec npx -y --package="$TAILWIND_CLI_PKG" sh -c '
    cli_bin="$(command -v tailwindcss)"
    cli_real="$(readlink -f "$cli_bin")"
    pkg_dir="$(dirname "$(dirname "$cli_real")")"
    node_modules_dir="$(dirname "$pkg_dir")"
    if [ "$(basename "$node_modules_dir")" = "@tailwindcss" ]; then
        node_modules_dir="$(dirname "$node_modules_dir")"
    fi
    NODE_PATH="$node_modules_dir${NODE_PATH:+:$NODE_PATH}" exec "$cli_bin" -i "$1" -o "$2" --minify
' _ "$INPUT" "$OUTPUT"
