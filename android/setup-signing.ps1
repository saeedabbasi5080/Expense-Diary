# Run from project root:  .\android\setup-signing.ps1
# Creates upload-keystore.jks and key.properties for release signing.

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path $PSScriptRoot -Parent
$keytool = "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"
$keystorePath = Join-Path $PSScriptRoot "app\upload-keystore.jks"
$propsPath = Join-Path $PSScriptRoot "key.properties"

if (-not (Test-Path $keytool)) {
    Write-Error "keytool not found at: $keytool"
}

Write-Host "Enter a password for the release keystore (remember it!):"
$pass = Read-Host

if ([string]::IsNullOrWhiteSpace($pass)) {
    Write-Error "Password cannot be empty."
}

if (Test-Path $keystorePath) {
    Remove-Item $keystorePath -Force
}

& $keytool -genkey -v `
    -keystore $keystorePath `
    -keyalg RSA -keysize 2048 -validity 10000 `
    -alias upload `
    -storepass $pass -keypass $pass `
    -dname "CN=Kharjam, OU=Development, O=kharjam, L=Tehran, ST=Tehran, C=IR"

& $keytool -list -keystore $keystorePath -storepass $pass -alias upload | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Error "Keystore verification failed."
}

$size = (Get-Item $keystorePath).Length
if ($size -lt 1000) {
    Write-Error "Keystore looks invalid (size: $size bytes)."
}

$content = @"
storePassword=$pass
keyPassword=$pass
keyAlias=upload
storeFile=app/upload-keystore.jks
"@

$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllText($propsPath, $content, $utf8NoBom)

Write-Host ""
Write-Host "Done. Keystore size: $size bytes"
Write-Host "Files created:"
Write-Host "  $keystorePath"
Write-Host "  $propsPath"
Write-Host ""
Write-Host "Now run:  flutter build apk --release"
