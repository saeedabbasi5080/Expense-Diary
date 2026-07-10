# Build release APK for Kharjam
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent

$sdk = "$env:LOCALAPPDATA\Android\Sdk"
if (-not (Test-Path $sdk)) {
    Write-Host "Android SDK پیدا نشد: $sdk" -ForegroundColor Red
    Write-Host "Android Studio > SDK Manager > مسیر SDK را نصب کنید."
    exit 1
}

# Use Android Studio Java (system Java 26 breaks sdkmanager)
$jbr = "C:\Program Files\Android\Android Studio\jbr"
if (Test-Path $jbr) {
    $env:JAVA_HOME = $jbr
    $env:PATH = "$jbr\bin;$env:PATH"
}

$env:ANDROID_HOME = $sdk
$env:ANDROID_SDK_ROOT = $sdk

# Persistent Gradle cache (not Cursor sandbox temp)
$gradleHome = "$env:USERPROFILE\.gradle"
if (-not (Test-Path $gradleHome)) { New-Item -ItemType Directory -Path $gradleHome | Out-Null }
$env:GRADLE_USER_HOME = $gradleHome

[Environment]::SetEnvironmentVariable('ANDROID_HOME', $sdk, 'User')
[Environment]::SetEnvironmentVariable('ANDROID_SDK_ROOT', $sdk, 'User')

# NDK is ~2 GB; install once via Android Studio to avoid hour-long Gradle download
$ndkDir = Join-Path $sdk "ndk"
$ndkReady = $false
if (Test-Path $ndkDir) {
    $ndkSizeMb = [math]::Round(
        (Get-ChildItem $ndkDir -Recurse -ErrorAction SilentlyContinue |
            Measure-Object -Property Length -Sum).Sum / 1MB
    )
    if ($ndkSizeMb -gt 500) { $ndkReady = $true }
}

if (-not $ndkReady) {
    Write-Host ""
    Write-Host "NDK نصب نیست یا ناقص است (Gradle می‌خواهد ~2GB دانلود کند — خیلی کند می‌شود)." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "قبل از بیلد این کار را بکنید:"
    Write-Host "  Android Studio > Settings > Languages & Frameworks > Android SDK"
    Write-Host "  تب SDK Tools > NDK (Side by side) را تیک بزنید > Apply"
    Write-Host ""
    $answer = Read-Host "ادامه بدهم؟ (y/n)"
    if ($answer -notmatch '^[yY]') { exit 0 }
}

$localProps = Join-Path $root "android\local.properties"
$flutterSdk = (flutter sdk-path 2>$null).Trim()
@"
sdk.dir=$($sdk.Replace('\', '\\'))
flutter.sdk=$($flutterSdk.Replace('\', '\\'))
"@ | Set-Content -Path $localProps -Encoding UTF8

Write-Host "SDK: $sdk" -ForegroundColor Green
Write-Host "Gradle cache: $gradleHome" -ForegroundColor Green

Set-Location $root
flutter pub get
flutter build apk --release

$apk = Join-Path $root "build\app\outputs\flutter-apk\app-release.apk"
Write-Host ""
if (Test-Path $apk) {
    Write-Host "APK آماده است:" -ForegroundColor Green
    Write-Host $apk
} else {
    Write-Host "ساخت APK ناموفق بود." -ForegroundColor Red
    exit 1
}
