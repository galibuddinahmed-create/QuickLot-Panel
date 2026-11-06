<#
.SYNOPSIS
    Installs QuickLot Panel into every MetaTrader 5 terminal on this PC, compiles it there,
    and saves a copy (sources + compiled .ex5) to Documents\QuickLot Panel.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\deploy.ps1

.NOTES
    Each terminal compiles with its own MetaEditor, so the .ex5 matches that terminal's build.
    Terminals with an old MT5 build (e.g. 5660, 5830) fail to compile the 3.16c-based code -
    update them (Help > Check Desktop Updates) and run the script again.

    Safety checks (skip them with -Force): the script stops if this copy of the repository is
    behind GitHub, or if a terminal already has a newer QuickLot Panel version installed.
    More than one clone exists on this PC, and an outdated one must not overwrite newer work.
#>
param(
    [switch]$SkipDocuments,
    [switch]$Force
)

$EaName = "QuickLot Panel"                       # Folder name in MQL5\Experts and the main .mq5 file name.
$Source = (Resolve-Path (Join-Path $PSScriptRoot "..\MQL5\Experts\Position Sizer")).Path

function Get-QuickLotVersion([string]$mq5)
{
    if (-not (Test-Path $mq5)) { return $null }
    $line = Select-String -Path $mq5 -Pattern '#define VERSION "([0-9.]+)"' | Select-Object -First 1
    if ($line) { return [version]$line.Matches[0].Groups[1].Value }
    return $null
}

$terminalsRoot = Join-Path $env:APPDATA "MetaQuotes\Terminal"
$terminals = Get-ChildItem $terminalsRoot -Directory | Where-Object {
    (Test-Path (Join-Path $_.FullName "MQL5")) -and (Test-Path (Join-Path $_.FullName "origin.txt"))
}

if (-not $Force)
{
    # 1. This copy must not be behind GitHub (another clone may have pushed newer versions).
    $repo = Split-Path $PSScriptRoot -Parent
    if (Get-Command git -ErrorAction SilentlyContinue)
    {
        & git -C $repo fetch -q origin 2>&1 | Out-Null
        $behind = & git -C $repo rev-list --count "HEAD..origin/main" 2>&1
        if (($LASTEXITCODE -eq 0) -and ([int]$behind -gt 0))
        {
            Write-Warning "This copy ($repo) is $behind commit(s) behind GitHub. Run 'git pull' first, so newer versions aren't overwritten. (Use -Force to deploy anyway.)"
            exit 1
        }
    }
    # 2. Never replace a newer installed version with an older one.
    $sourceVersion = Get-QuickLotVersion (Join-Path $Source "$EaName.mq5")
    foreach ($t in $terminals)
    {
        $installed = Get-QuickLotVersion (Join-Path $t.FullName "MQL5\Experts\$EaName\$EaName.mq5")
        if (($installed) -and ($sourceVersion) -and ($installed -gt $sourceVersion))
        {
            $installDir = (Get-Content (Join-Path $t.FullName "origin.txt") -Raw -Encoding Unicode).Trim()
            Write-Warning "$(Split-Path $installDir -Leaf) already has QuickLot Panel $installed installed, newer than this copy's $sourceVersion. Update this copy first. (Use -Force to deploy anyway.)"
            exit 1
        }
    }
}

$ErrorActionPreference = "Stop"

$compiledEx5 = $null
$results = foreach ($t in $terminals) {
    $installDir = (Get-Content (Join-Path $t.FullName "origin.txt") -Raw -Encoding Unicode).Trim()
    $metaEditor = Join-Path $installDir "MetaEditor64.exe"
    $terminalExe = Join-Path $installDir "terminal64.exe"
    $build = if (Test-Path $terminalExe) { (Get-Item $terminalExe).VersionInfo.FilePrivatePart } else { "?" }

    $target = Join-Path $t.FullName "MQL5\Experts\$EaName"
    New-Item -ItemType Directory -Force $target | Out-Null
    Copy-Item -Recurse -Force (Join-Path $Source "*") $target

    if (-not (Test-Path $metaEditor)) {
        [pscustomobject]@{ Terminal = (Split-Path $installDir -Leaf); Build = $build; Result = "copied; MetaEditor64.exe not found" }
        continue
    }

    $log = Join-Path $env:TEMP "quicklot_compile_$($t.Name).log"
    Start-Process -FilePath $metaEditor -ArgumentList "/compile:`"$target\$EaName.mq5`"", "/log:`"$log`"" -Wait | Out-Null
    $result = (Get-Content $log -Encoding Unicode | Where-Object { $_ -match '^Result' }) -replace ', \d+ ms elapsed.*', ''
    if ($result -match '^Result: 0 errors') { $compiledEx5 = Join-Path $target "$EaName.ex5" }
    else { $result += "  (see $log)" }

    [pscustomobject]@{ Terminal = (Split-Path $installDir -Leaf); Build = $build; Result = $result }
}
$results | Format-Table -AutoSize

if (-not $SkipDocuments) {
    $docs = Join-Path ([Environment]::GetFolderPath("MyDocuments")) $EaName
    New-Item -ItemType Directory -Force $docs | Out-Null
    Copy-Item -Recurse -Force (Join-Path $Source "*") $docs
    if ($compiledEx5) { Copy-Item -Force $compiledEx5 $docs }
    "Documents copy: $docs"
}
