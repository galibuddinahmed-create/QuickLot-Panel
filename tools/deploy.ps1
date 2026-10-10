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
#>
param(
    [switch]$SkipDocuments
)

$ErrorActionPreference = "Stop"
$EaName = "QuickLot Panel"                       # Folder name in MQL5\Experts and the main .mq5 file name.
$Source = (Resolve-Path (Join-Path $PSScriptRoot "..\MQL5\Experts\Position Sizer")).Path

$terminalsRoot = Join-Path $env:APPDATA "MetaQuotes\Terminal"
$terminals = Get-ChildItem $terminalsRoot -Directory | Where-Object {
    (Test-Path (Join-Path $_.FullName "MQL5")) -and (Test-Path (Join-Path $_.FullName "origin.txt"))
}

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
