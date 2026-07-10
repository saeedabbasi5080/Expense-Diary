# Download Drift web assets (sqlite3.wasm + drift_worker.js) into web/

$ErrorActionPreference = "Stop"
$webDir = Join-Path $PSScriptRoot ".." "web" | Resolve-Path

Write-Host "Downloading to $webDir ..."

curl.exe -L -o (Join-Path $webDir "sqlite3.wasm") `
  "https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-2.9.0/sqlite3.wasm"

curl.exe -L -o (Join-Path $webDir "drift_worker.js") `
  "https://github.com/simolus3/drift/releases/download/drift-2.31.0/drift_worker.js"

$fontsDir = Join-Path $PSScriptRoot ".." "assets" "fonts" | Resolve-Path -ErrorAction SilentlyContinue
if (-not $fontsDir) {
  $fontsDir = (New-Item -ItemType Directory -Force -Path (Join-Path $PSScriptRoot ".." "assets" "fonts")).FullName
}
Write-Host "Downloading Vazirmatn fonts..."
curl.exe -L -o (Join-Path $fontsDir "Vazirmatn-Regular.ttf") `
  "https://github.com/rastikervand/Vazirmatn/raw/master/fonts/ttf/Vazirmatn-Regular.ttf"
curl.exe -L -o (Join-Path $fontsDir "Vazirmatn-Medium.ttf") `
  "https://github.com/rastikervand/Vazirmatn/raw/master/fonts/ttf/Vazirmatn-Medium.ttf"
curl.exe -L -o (Join-Path $fontsDir "Vazirmatn-Bold.ttf") `
  "https://github.com/rastikervand/Vazirmatn/raw/master/fonts/ttf/Vazirmatn-Bold.ttf"

Write-Host "Done. Run: flutter run -d chrome --no-web-resources-cdn"
