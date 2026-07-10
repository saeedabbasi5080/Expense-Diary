# Build release APK for Kharjam
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent

# Common SDK locations on Windows
$sdkCandidates = @(
    $env:ANDROID_HOME,
    $env:ANDROID_SDK_ROOT,
    "$env:LOCALAPPDATA\Android\Sdk",
    "C:\Users\saeid\AndroidSDK"
) | Where-Object { $_ -and (Test-Path $_) }

if ($sdkCandidates.Count -eq 0) {
    Write-Host ""
    Write-Host "Android SDK پیدا نشد." -ForegroundColor Red
    Write-Host ""
    Write-Host "مراحل نصب:"
    Write-Host "1. Android Studio را باز کنید"
    Write-Host "2. More Actions > SDK Manager (یا File > Settings > Languages & Frameworks > Android SDK)"
    Write-Host "3. Android SDK Location معمولاً: $env:LOCALAPPDATA\Android\Sdk"
    Write-Host "4. تب SDK Platforms: Android 14 (API 34) را تیک بزنید"
    Write-Host "5. تب SDK Tools: Android SDK Build-Tools و Platform-Tools را تیک بزنید"
    Write-Host "6. Apply > OK"
    Write-Host ""
    Write-Host "بعد در PowerShell:"
    Write-Host '  $env:ANDROID_HOME = "' + "$env:LOCALAPPDATA\Android\Sdk" + '"'
    Write-Host "  [Environment]::SetEnvironmentVariable('ANDROID_HOME', `$env:ANDROID_HOME, 'User')"
    Write-Host "  flutter doctor"
  exit 1
}

$sdk = $sdkCandidates[0]
Write-Host "Using Android SDK: $sdk" -ForegroundColor Green

$localProps = Join-Path $root "android\local.properties"
$flutterSdk = (flutter sdk-path 2>$null).Trim()
@"
sdk.dir=$($sdk.Replace('\', '\\'))
flutter.sdk=$($flutterSdk.Replace('\', '\\'))
"@ | Set-Content -Path $localProps -Encoding UTF8

Set-Location $root
flutter pub get
flutter build apk --release

$apk = Join-Path $root "build\app\outputs\flutter-apk\app-release.apk"
Write-Host ""
if (Test-Path $apk) {
    Write-Host "APK آماده است:" -ForegroundColor Green
    Write-Host $apk
    Write-Host ""
    Write-Host "برای نصب روی گوشی:"
    Write-Host "  - فایل را به گوشی منتقل کنید و باز کنید"
    Write-Host "  - یا با USB: adb install `"$apk`""
} else {
    Write-Host "ساخت APK ناموفق بود." -ForegroundColor Red
}
