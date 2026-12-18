#requires -Version 5.1
param(
    [switch]$Clean
)
$ErrorActionPreference = 'Stop'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

if ($Clean) {
    Write-Host '[CLEAN] removing build artifacts...'
    Remove-Item -Recurse -Force "$scriptDir\build","$scriptDir\__pycache__","$scriptDir\AntiDPI_Tray.spec","$scriptDir\AntiDPI_Tray.exe" -ErrorAction SilentlyContinue
}

$exePath = Join-Path $scriptDir 'AntiDPI_Tray.exe'
if (Test-Path $exePath) {
    Write-Host "[SKIP] AntiDPI_Tray.exe already exists at $exePath - skipping build."
    exit 0
}

$pyinstaller = Get-Command pyinstaller.exe -ErrorAction SilentlyContinue
if (-not $pyinstaller) {
    throw 'pyinstaller not found. Install it first: pip install pyinstaller'
}

Write-Host "Building AntiDPI_Tray.exe from $scriptDir\AntiDPI_Tray.py"
& pyinstaller `
    --noconsole `
    --onefile `
    --name AntiDPI_Tray `
    --workpath "$scriptDir\build" `
    --distpath "$scriptDir" `
    "$scriptDir\AntiDPI_Tray.py"

if (-not (Test-Path "$scriptDir\AntiDPI_Tray.exe")) {
    throw 'AntiDPI_Tray.exe was not produced by the build'
}

Write-Host "[OK] Built: $scriptDir\AntiDPI_Tray.exe"
Write-Host '[TIP] Remove the build folder if you do not need it: Remove-Item -Recurse -Force build'
