[CmdletBinding()]
param(
    [switch]$Watch
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$rootDir = Split-Path -Parent $PSScriptRoot
$blogDir = Join-Path (Join-Path $rootDir 'src') 'JoaoDotNet.Blog'
$inputFile = Join-Path (Join-Path $blogDir 'Styles') 'app.css'
$outputDir = Join-Path (Join-Path $blogDir 'wwwroot') 'css'
$outputFile = Join-Path $outputDir 'app.css'

if (-not (Test-Path -LiteralPath $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}

$tailwindArgs = @('-i', $inputFile, '-o', $outputFile)
if ($Watch) {
    $tailwindArgs += '--watch'
} else {
    $tailwindArgs += '--minify'
}

$tailwindCmd = Get-Command tailwindcss -ErrorAction SilentlyContinue
if ($null -ne $tailwindCmd) {
    & $tailwindCmd.Source @tailwindArgs
    exit $LASTEXITCODE
}

$npxCmd = Get-Command npx -ErrorAction SilentlyContinue
if ($null -eq $npxCmd) {
    Write-Error "Neither 'tailwindcss' nor 'npx' was found on PATH. Install Node.js or the Tailwind CSS v4 CLI."
    exit 1
}

# When running @tailwindcss/cli via npx without a local node_modules folder,
# expose the npx cache's node_modules via NODE_PATH so `@import "tailwindcss";` resolves.
$runnerPath = Join-Path ([System.IO.Path]::GetTempPath()) ("build-tailwind-{0}.cjs" -f [System.Guid]::NewGuid().ToString('N'))
$runnerSource = @'
'use strict';

const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const pathEntries = (process.env.PATH || '').split(path.delimiter).filter(Boolean);
const cliNodeModules = pathEntries
    .map((entry) => path.resolve(entry, '..'))
    .find((dir) =>
        fs.existsSync(path.join(dir, '@tailwindcss', 'cli', 'package.json')) &&
        fs.existsSync(path.join(dir, 'tailwindcss', 'package.json'))
    );

if (!cliNodeModules) {
    console.error('Could not locate @tailwindcss/cli node_modules in the npx environment.');
    process.exit(1);
}

const pkgPath = path.join(cliNodeModules, '@tailwindcss', 'cli', 'package.json');
const pkg = JSON.parse(fs.readFileSync(pkgPath, 'utf8'));
const binRel = typeof pkg.bin === 'string' ? pkg.bin : pkg.bin.tailwindcss;
const cliEntry = path.resolve(path.dirname(pkgPath), binRel);

const nodePath = process.env.NODE_PATH
    ? cliNodeModules + path.delimiter + process.env.NODE_PATH
    : cliNodeModules;

const result = spawnSync(process.execPath, [cliEntry, ...process.argv.slice(2)], {
    stdio: 'inherit',
    env: { ...process.env, NODE_PATH: nodePath }
});

if (result.error) {
    console.error(result.error);
    process.exit(1);
}

process.exit(result.status ?? 1);
'@

try {
    Set-Content -LiteralPath $runnerPath -Value $runnerSource -Encoding UTF8
    & $npxCmd.Source -y --package=@tailwindcss/cli@4 node $runnerPath @tailwindArgs
    exit $LASTEXITCODE
} finally {
    if (Test-Path -LiteralPath $runnerPath) {
        Remove-Item -LiteralPath $runnerPath -Force -ErrorAction SilentlyContinue
    }
}
