[CmdletBinding()]
param(
    [string]$InputPath,
    [string]$OutputPath
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($InputPath)) {
    $InputPath = Join-Path $repoRoot 'src\JoaoDotNet.Blog\Styles\app.css'
}
if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = Join-Path $repoRoot 'src\JoaoDotNet.Blog\wwwroot\css\app.css'
}

$resolvedInput = [System.IO.Path]::GetFullPath($InputPath)
$resolvedOutput = [System.IO.Path]::GetFullPath($OutputPath)
$outputDir = Split-Path -Parent $resolvedOutput
if (-not [string]::IsNullOrWhiteSpace($outputDir) -and -not (Test-Path -LiteralPath $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}

$tailwindCliPkg = '@tailwindcss/cli@4.3.5'

$globalTw = Get-Command tailwindcss -ErrorAction SilentlyContinue
if ($null -ne $globalTw) {
    $prevErrorAction = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $helpText = (& $globalTw.Source --help 2>&1 | Out-String)
    }
    finally {
        $ErrorActionPreference = $prevErrorAction
    }

    if ($helpText -match 'tailwindcss v4\.') {
        & $globalTw.Source -i $resolvedInput -o $resolvedOutput --minify
        if ($LASTEXITCODE -ne 0) {
            throw "tailwindcss failed with exit code $LASTEXITCODE."
        }
        exit 0
    }
}

$npxCmd = Get-Command npx.cmd -ErrorAction SilentlyContinue
if ($null -eq $npxCmd) {
    throw 'Neither Tailwind CSS v4 (tailwindcss) nor npx.cmd was found on PATH. Install Node.js to build CSS.'
}

# Single-quoted JS only to avoid Windows PowerShell 5.1 native-argument double-quote stripping.
$nodeScript = @'
const fs = require('fs');
const path = require('path');
const cp = require('child_process');
const binSuffix = path.join('node_modules', '.bin').toLowerCase();
const binDir = (process.env.PATH || '')
    .split(path.delimiter)
    .find((p) => p.toLowerCase().endsWith(binSuffix) && fs.existsSync(path.join(p, 'tailwindcss.cmd')));
if (!binDir) {
    console.error('Could not locate tailwindcss.cmd inside npx cache.');
    process.exit(1);
}
const nodeModulesDir = path.dirname(binDir);
const pkgDir = path.join(nodeModulesDir, '@tailwindcss', 'cli');
const pkg = JSON.parse(fs.readFileSync(path.join(pkgDir, 'package.json'), 'utf8'));
const binRel = typeof pkg.bin === 'string' ? pkg.bin : pkg.bin.tailwindcss;
const cliEntry = path.resolve(pkgDir, binRel);
const env = Object.assign({}, process.env, {
    NODE_PATH: nodeModulesDir + (process.env.NODE_PATH ? path.delimiter + process.env.NODE_PATH : '')
});
const result = cp.spawnSync(process.execPath, [cliEntry, '-i', process.argv[1], '-o', process.argv[2], '--minify'], {
    stdio: 'inherit',
    env: env
});
if (result.error) {
    console.error(result.error.message);
    process.exit(1);
}
process.exit(result.status == null ? 1 : result.status);
'@

# Collapse newlines so cmd.exe / npx.cmd forwards -e cleanly.
$nodeScriptSingleLine = ($nodeScript -replace '\r?\n', ' ').Trim()

& $npxCmd.Source -y --package=$tailwindCliPkg node -e $nodeScriptSingleLine $resolvedInput $resolvedOutput
if ($LASTEXITCODE -ne 0) {
    throw "Tailwind CSS build via $tailwindCliPkg failed with exit code $LASTEXITCODE."
}
