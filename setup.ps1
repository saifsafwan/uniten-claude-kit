# Setup for the UNITEN Claude kit. Safe to run again.
# 1. Checks the tools you need and says how to get what is missing.
# 2. Lets you choose which repos Claude can work in: add, change a path, remove.
# Run from the kit folder:  powershell -ExecutionPolicy Bypass -File .\setup.ps1
# Only change your repos (skip the tool checks):  powershell -ExecutionPolicy Bypass -File .\setup.ps1 -Repos

param([switch]$Repos)

$kit = $PSScriptRoot
$localNotes = Join-Path $kit 'CLAUDE.local.md'
$settingsFile = Join-Path $kit '.claude\settings.local.json'
$teamRepos = 'UNITEN365', 'Info365', 'CPOnline', 'OldSystem'

function Test-Tool($name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }

function Write-Check($ok, $label, $fix) {
    if ($ok) { Write-Host "  OK       $label" -ForegroundColor Green }
    else     { Write-Host "  MISSING  $label" -ForegroundColor Yellow; if ($fix) { Write-Host "           $fix" } }
}

function Write-Utf8($path, $text) {
    [System.IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding $false))
}

function Add-LocalNote($line) {
    if ((Test-Path $localNotes) -and (Select-String -Path $localNotes -SimpleMatch $line -Quiet)) { return }
    if (-not (Test-Path $localNotes)) {
        Set-Content -Path $localNotes -Encoding utf8 "# My machine only (not shared, in .gitignore)`r`n"
    }
    Add-Content -Path $localNotes -Encoding utf8 "- $line"
}

# ---------- Repo list helpers ----------

# Full path with forward slashes, or $null when the folder does not exist.
function ConvertTo-RepoPath($path) {
    if ([string]::IsNullOrWhiteSpace($path)) { return $null }
    $path = $path.Trim().Trim('"')
    if (-not (Test-Path $path -PathType Container)) { return $null }
    (Resolve-Path $path).Path -replace '\\', '/'
}

function Read-Settings {
    if (Test-Path $settingsFile) { Get-Content $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json }
    else { New-Object PSObject }
}

function Show-Repos($list) {
    if ($list.Count -eq 0) { Write-Host '  (none yet)'; return }
    for ($i = 0; $i -lt $list.Count; $i++) {
        $path = $list[$i]
        $state = if (Test-Path $path) { '' } else { '   <- folder not found, change or remove it' }
        Write-Host ('  {0,2}. {1,-22} {2}{3}' -f ($i + 1), (Split-Path $path -Leaf), $path, $state)
    }
}

# Asks for one number from the list. Returns its index, or -1.
function Read-Choice($prompt, $count) {
    $answer = Read-Host $prompt
    $number = 0
    if ([int]::TryParse($answer, [ref]$number) -and $number -ge 1 -and $number -le $count) { return $number - 1 }
    if ($answer) { Write-Host '  Not a number from the list.' -ForegroundColor Yellow }
    return -1
}

# Asks for a folder path. Returns it, or $null.
function Read-RepoPath($prompt) {
    $path = ConvertTo-RepoPath (Read-Host $prompt)
    if (-not $path) { Write-Host '  Folder not found. Nothing changed.' -ForegroundColor Yellow; return $null }
    if (-not (Test-Path (Join-Path $path '.git'))) { Write-Host '  Note: this folder is not a git repo.' -ForegroundColor Yellow }
    return $path
}

# Lists the repos in one folder and adds the ones you pick.
function Find-Repos($list) {
    $default = Split-Path $kit -Parent
    $folder = Read-Host "Folder that holds your repos [$default]"
    if ([string]::IsNullOrWhiteSpace($folder)) { $folder = $default }
    $folder = ConvertTo-RepoPath $folder
    if (-not $folder) { Write-Host '  Folder not found.' -ForegroundColor Yellow; return $list }

    $kitPath = ConvertTo-RepoPath $kit
    $found = @(Get-ChildItem $folder -Directory |
        Where-Object { (Test-Path (Join-Path $_.FullName '.git')) -or ($teamRepos -contains $_.Name) } |
        ForEach-Object { $_.FullName -replace '\\', '/' } |
        Where-Object { $_ -ne $kitPath -and $list -notcontains $_ })

    if ($found.Count -eq 0) {
        Write-Host "  No new repos in $folder. Use [A] to add one by its path." -ForegroundColor Yellow
        return $list
    }

    Write-Host "  Repos in ${folder}:"
    for ($i = 0; $i -lt $found.Count; $i++) {
        Write-Host ('  {0,2}. {1}' -f ($i + 1), (Split-Path $found[$i] -Leaf))
    }
    $answer = Read-Host 'Which ones? Numbers like 1,3 / all / Enter for none'
    if ($answer.Trim() -eq 'all') { return @($list + $found) }

    foreach ($part in ($answer -split '[,\s]+' | Where-Object { $_ })) {
        $number = 0
        if ([int]::TryParse($part, [ref]$number) -and $number -ge 1 -and $number -le $found.Count) {
            if ($list -notcontains $found[$number - 1]) { $list = @($list + $found[$number - 1]) }
        } else {
            Write-Host "  Skipped '$part': not a number from the list." -ForegroundColor Yellow
        }
    }
    return $list
}

# Keeps a "My repos" table in CLAUDE.local.md, so Claude knows the names and paths.
function Update-LocalRepoNote($list) {
    $lines = @(
        '<!-- repos: written by setup.ps1. Change with: .\setup.ps1 -Repos -->',
        '## My repos (Claude may work in these folders)',
        '| Repo | Path | Team notes |',
        '|---|---|---|'
    )
    foreach ($path in $list) {
        $name = Split-Path $path -Leaf
        $notes = if (Test-Path (Join-Path $kit "repos\$name.md")) { "repos/$name.md" } else { 'none (my own project)' }
        $lines += "| $name | ``$path`` | $notes |"
    }
    if ($list.Count -eq 0) { $lines += '| (none) | | |' }
    $lines += '<!-- /repos -->'
    $block = $lines -join "`r`n"

    $text = if (Test-Path $localNotes) { [System.IO.File]::ReadAllText($localNotes) }
            else { "# My machine only (not shared, in .gitignore)`r`n" }
    $pattern = '(?s)<!-- repos:.*?<!-- /repos -->'
    if ($text -match $pattern) { $text = [regex]::Replace($text, $pattern, $block.Replace('$', '$$')) }
    else { $text = $text.TrimEnd() + "`r`n`r`n" + $block + "`r`n" }
    Write-Utf8 $localNotes $text
}

function Save-Repos($list) {
    $settings = Read-Settings
    if (-not $settings.permissions) { $settings | Add-Member -NotePropertyName permissions -NotePropertyValue (New-Object PSObject) }
    # Keep anything else in the personal settings file; only replace the repo list.
    $settings.permissions | Add-Member -NotePropertyName additionalDirectories -NotePropertyValue ([string[]]$list) -Force
    Write-Utf8 $settingsFile ($settings | ConvertTo-Json -Depth 10)
    Update-LocalRepoNote $list
}

# ---------- 1. Tools ----------

if (-not $Repos) {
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
}

# ---------- 2. Repos ----------

Write-Host "`n2. Your repos" -ForegroundColor Cyan

$settings = Read-Settings
$repoList = @()
if ($settings.permissions -and $settings.permissions.additionalDirectories) {
    $repoList = @($settings.permissions.additionalDirectories | ForEach-Object { $_ -replace '\\', '/' })
}
if ($repoList.Count -eq 0) { $repoList = @(Find-Repos $repoList) }

:menu while ($true) {
    Write-Host "`nRepos Claude can work in:" -ForegroundColor Cyan
    Show-Repos $repoList
    Write-Host "`n  [F] Find repos in a folder   [A] Add one by path   [C] Change a path   [R] Remove"
    Write-Host   "  [S] Save and finish          [Q] Quit without saving"

    switch ((Read-Host 'Choose').Trim().ToUpper()) {
        'F' { $repoList = @(Find-Repos $repoList) }
        'A' {
            $path = Read-RepoPath 'Full path of the repo'
            if ($path -and $repoList -notcontains $path) { $repoList = @($repoList + $path) }
        }
        'C' {
            if ($repoList.Count -eq 0) { break }
            $index = Read-Choice 'Number of the repo to change' $repoList.Count
            if ($index -lt 0) { break }
            $path = Read-RepoPath "New path for $(Split-Path $repoList[$index] -Leaf)"
            if ($path) { $repoList[$index] = $path }
        }
        'R' {
            if ($repoList.Count -eq 0) { break }
            $index = Read-Choice 'Number of the repo to remove' $repoList.Count
            if ($index -lt 0) { break }
            $removed = $repoList[$index]
            $repoList = @($repoList | Where-Object { $_ -ne $removed })
            Write-Host "  Removed $removed (only from Claude's list; the folder is not touched)."
        }
        'S' { break menu }
        'Q' { Write-Host 'Nothing saved.'; exit 0 }
        default { Write-Host '  Type one of the letters in brackets.' -ForegroundColor Yellow }
    }
}

$missing = @($repoList | Where-Object { -not (Test-Path $_) })
if ($missing.Count -gt 0) { Write-Host "  Saved, but these folders are not found: $($missing -join ', ')" -ForegroundColor Yellow }
if ($repoList.Count -eq 0) { Write-Host '  No repos saved. Claude can only work in the kit folder.' -ForegroundColor Yellow }
Save-Repos $repoList

Write-Host "`nDone. Start Claude in this folder:" -ForegroundColor Cyan
Write-Host "  cd `"$kit`""
Write-Host "  claude"
Write-Host "Change your repos later:  powershell -ExecutionPolicy Bypass -File .\setup.ps1 -Repos"
Write-Host "Already in Claude? Restart it to pick up the new list."
