#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
INPUT="${ROOT_DIR}/src/JoaoDotNet.Blog/Styles/app.css"
OUTPUT="${ROOT_DIR}/src/JoaoDotNet.Blog/wwwroot/css/app.css"

mkdir -p -- "$(dirname -- "${OUTPUT}")"

if command -v tailwindcss >/dev/null 2>&1; then
    exec tailwindcss -i "${INPUT}" -o "${OUTPUT}" --minify
fi

# When running @tailwindcss/cli via npx without a local node_modules folder,
# expose the CLI cache's node_modules via NODE_PATH so `@import "tailwindcss";` resolves.
exec npx -y --package=@tailwindcss/cli@4 bash -c '
    set -euo pipefail
    cli_bin="$(command -v tailwindcss)"
    cli_nm="$(dirname -- "$(dirname -- "${cli_bin}")")"
    NODE_PATH="${cli_nm}${NODE_PATH:+:${NODE_PATH}}" exec "${cli_bin}" -i "$1" -o "$2" --minify
' -- "${INPUT}" "${OUTPUT}"
