# One-time setup for the UNITEN Claude kit.
# 1. Checks the tools you need and says how to get what is missing.
# 2. Tells Claude where your repos are.
# Run from the kit folder:  powershell -ExecutionPolicy Bypass -File .\setup.ps1

$kit = $PSScriptRoot
$localNotes = Join-Path $kit 'CLAUDE.local.md'

function Test-Tool($name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }

function Write-Check($ok, $label, $fix) {
    if ($ok) { Write-Host "  OK       $label" -ForegroundColor Green }
    else     { Write-Host "  MISSING  $label" -ForegroundColor Yellow; if ($fix) { Write-Host "           $fix" } }
}

function Add-LocalNote($line) {
    if ((Test-Path $localNotes) -and (Select-String -Path $localNotes -SimpleMatch $line -Quiet)) { return }
    if (-not (Test-Path $localNotes)) {
        Set-Content -Path $localNotes -Encoding utf8 "# My machine only (not shared, in .gitignore)`r`n"
    }
    Add-Content -Path $localNotes -Encoding utf8 "- $line"
}

Write-Host "`n1. Checking tools" -ForegroundColor Cyan

Write-Check (Test-Tool 'claude') 'Claude Code' 'Install: https://code.claude.com/docs (see the training)'
Write-Check (Test-Tool 'git')    'Git'         'Install: winget install Git.Git'
Write-Check (Test-Tool 'dotnet') '.NET SDK (you build and run the apps yourself)' 'Install with Visual Studio, or: winget install Microsoft.DotNet.SDK.10'

# sqlcmd: on PATH, or in a known install folder
$sqlcmd = (Get-Command sqlcmd -ErrorAction SilentlyContinue).Source
if (-not $sqlcmd) {
    $sqlcmd = Get-ChildItem 'C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\*\Tools\Binn\sqlcmd.exe' -ErrorAction SilentlyContinue |
              Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
    if ($sqlcmd) { Add-LocalNote "sqlcmd is not on PATH here. Use the full path: ``$sqlcmd``" }
}
Write-Check ([bool]$sqlcmd) "sqlcmd (database checks) $sqlcmd" 'Install: winget install Microsoft.Sqlcmd'

if ($sqlcmd) {
    & $sqlcmd -S Aryan -d UnitenBackup -E -C -l 5 -b -Q "SET NOCOUNT ON; SELECT 1" *> $null
    Write-Check ($LASTEXITCODE -eq 0) 'Test database Aryan/UnitenBackup reachable' 'Check VPN and that your Windows login has read access, then run setup again'
}

$hasNode = Test-Tool 'node'
Write-Check $hasNode 'Node.js (only for Playwright CLI)' 'Install: winget install OpenJS.NodeJS.LTS'

if (Test-Tool 'playwright-cli') {
    Write-Check $true 'Playwright CLI (browser tests)'
} elseif ($hasNode) {
    Write-Check $false 'Playwright CLI (browser tests)' 'Without it, /test uses Claude in Chrome.'
    $answer = Read-Host '           Install Playwright CLI now with npm? (y/n)'
    if ($answer -eq 'y') {
        npm install -g '@playwright/cli@latest'
        Write-Check (Test-Tool 'playwright-cli') 'Playwright CLI installed' 'Install failed. Try again later, /test still works without it.'
    }
} else {
    Write-Check $false 'Playwright CLI (browser tests)' 'Needs Node.js first. Without it, /test uses Claude in Chrome.'
}

Write-Host "`n2. Where are your repos?" -ForegroundColor Cyan
$default = Split-Path $kit -Parent
$parent = Read-Host "Folder that holds UNITEN365, Info365, CPOnline... [$default]"
if ([string]::IsNullOrWhiteSpace($parent)) { $parent = $default }

$found = @()
foreach ($name in 'UNITEN365', 'Info365', 'CPOnline', 'OldSystem') {
    $path = Join-Path $parent $name
    if (-not (Test-Path $path)) {
        $other = Read-Host "  $name not in $parent. Its full path (Enter to skip)"
        if ($other) { $path = $other.Trim('"') }
    }
    Write-Check (Test-Path $path) "$name  $path" '(skipped)'
    if (Test-Path $path) { $found += ((Resolve-Path $path).Path -replace '\\', '/') }
}

if ($found.Count -eq 0) {
    Write-Host "No repos found. Nothing written. Run setup again with the right folder." -ForegroundColor Yellow
    exit 1
}

# Keep anything else already in the personal settings file; only replace the repo list.
$target = Join-Path $kit '.claude\settings.local.json'
$settings = if (Test-Path $target) { Get-Content $target -Raw -Encoding UTF8 | ConvertFrom-Json } else { New-Object PSObject }
if (-not $settings.permissions) { $settings | Add-Member -NotePropertyName permissions -NotePropertyValue (New-Object PSObject) }
$settings.permissions | Add-Member -NotePropertyName additionalDirectories -NotePropertyValue $found -Force
[System.IO.File]::WriteAllText($target, ($settings | ConvertTo-Json -Depth 10), (New-Object System.Text.UTF8Encoding $false))

Write-Host "`nDone. Start Claude in this folder:" -ForegroundColor Cyan
Write-Host "  cd `"$kit`""
Write-Host "  claude"
