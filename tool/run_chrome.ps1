# Run Kharjam on Chrome without Google CDN (works in Iran / offline)

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent

Write-Host "Setting up web assets..."
& (Join-Path $PSScriptRoot "setup_web.ps1")

Write-Host "Running on Chrome (local CanvasKit, bundled fonts)..."
Set-Location $root
flutter pub get
flutter run -d chrome --no-web-resources-cdn @args
