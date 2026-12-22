<#
.SYNOPSIS
    Build and package Squared Circle Tycoon (Full App + 4-Week Demo) for Steam, itch.io, Web, and Android.

.EXAMPLE
    .\steam_release\scripts\build_all.ps1 -Targets web_demo
    .\steam_release\scripts\build_all.ps1 -Targets win64_full,win64_demo,web_demo,android
    .\steam_release\scripts\build_all.ps1 -Targets all -SkipTests
#>
[CmdletBinding()]
param(
    [string[]]$Targets = @('win64_full', 'win64_demo', 'web_demo'),
    [switch]$SkipPubGet,
    [switch]$SkipTests,
    [switch]$AllowArm64WindowsBuild
)

$ErrorActionPreference = 'Stop'

$ScriptDir   = Split-Path -Parent $MyInvocation.MyCommand.Path
$ReleaseRoot = Split-Path -Parent $ScriptDir
$RepoRoot    = Split-Path -Parent $ReleaseRoot
$ContentDir  = Join-Path $ReleaseRoot 'content'
$DistDir     = Join-Path $ReleaseRoot 'dist'

Push-Location $RepoRoot
try {
    # Read version from pubspec.yaml
    $pubspecLine = Select-String -Path (Join-Path $RepoRoot 'pubspec.yaml') -Pattern '^version:\s*(.+)$' | Select-Object -First 1
    if (-not $pubspecLine) { throw 'Could not read version from pubspec.yaml' }
    $FullVersion = $pubspecLine.Matches[0].Groups[1].Value.Trim()
    $ShortVersion = ($FullVersion -split '\+')[0]

    Write-Host "=== Squared Circle Tycoon Release Packager (v$FullVersion) ===" -ForegroundColor Yellow

    if ($Targets -contains 'all') {
        $Targets = @('win64_full', 'win64_demo', 'web_demo', 'android_apk', 'android_aab')
    }

    if (-not (Test-Path $ContentDir)) { New-Item -ItemType Directory -Path $ContentDir | Out-Null }
    if (-not (Test-Path $DistDir))    { New-Item -ItemType Directory -Path $DistDir    | Out-Null }

    if (-not $SkipPubGet) {
        Write-Host "`n[1/3] Running flutter pub get..." -ForegroundColor Cyan
        flutter pub get
        if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed.' }
    }

    if (-not $SkipTests) {
        Write-Host "`n[2/3] Running flutter test..." -ForegroundColor Cyan
        flutter test
        if ($LASTEXITCODE -ne 0) { throw 'flutter test failed. Fix failing tests before packaging a release.' }
    }

    function Assert-WindowsX64Host {
        $arch = $env:PROCESSOR_ARCHITECTURE
        if ($arch -ne 'AMD64' -and -not $AllowArm64WindowsBuild) {
            throw @"
Detected Windows host architecture '$arch' (not AMD64/x64).
isar_flutter_libs 3.1.0+1 ships an x64-only isar.dll, so a native ARM64 Windows build will NOT run properly on Steam PCs.
Recommended: Run the GitHub Actions workflow 'Multi-Platform Release Builds' (.github/workflows/release-builds.yml) to build genuine Windows x64 Full + Demo packages, then unzip them into steam_release\content\win64_full\ and steam_release\content\win64_demo\.
Pass -AllowArm64WindowsBuild only if you intentionally want a local ARM64 test build.
"@
        }
    }

    function Copy-And-Zip {
        param(
            [string]$SourceDir,
            [string]$StageDir,
            [string]$ZipName
        )
        if (Test-Path $StageDir) { Remove-Item -Recurse -Force $StageDir }
        New-Item -ItemType Directory -Path $StageDir | Out-Null
        Copy-Item -Path (Join-Path $SourceDir '*') -Destination $StageDir -Recurse -Force

        $zipPath = Join-Path $DistDir $ZipName
        if (Test-Path $zipPath) { Remove-Item -Force $zipPath }
        Compress-Archive -Path (Join-Path $StageDir '*') -DestinationPath $zipPath -CompressionLevel Optimal
        Write-Host "  Staged: $StageDir" -ForegroundColor Green
        Write-Host "  Zipped: $zipPath" -ForegroundColor Green
    }

    Write-Host "`n[3/3] Building requested targets: $($Targets -join ', ')" -ForegroundColor Cyan

    foreach ($target in $Targets) {
        switch ($target.ToLowerInvariant()) {
            'win64_full' {
                Assert-WindowsX64Host
                Write-Host "`n--- Building Windows x64 FULL (v$FullVersion) ---" -ForegroundColor Yellow
                flutter build windows --release
                if ($LASTEXITCODE -ne 0) { throw 'Windows Full build failed.' }

                $outDir = if (Test-Path 'build\windows\x64\runner\Release') {
                    'build\windows\x64\runner\Release'
                } else {
                    'build\windows\arm64\runner\Release'
                }
                Copy-And-Zip -SourceDir $outDir `
                             -StageDir (Join-Path $ContentDir 'win64_full') `
                             -ZipName "SquaredCircleTycoon_v${ShortVersion}_Win64_Full.zip"
            }

            'win64_demo' {
                Assert-WindowsX64Host
                Write-Host "`n--- Building Windows x64 4-WEEK DEMO (v$FullVersion) ---" -ForegroundColor Yellow
                flutter build windows --release --dart-define=DEMO_MODE=true
                if ($LASTEXITCODE -ne 0) { throw 'Windows Demo build failed.' }

                $outDir = if (Test-Path 'build\windows\x64\runner\Release') {
                    'build\windows\x64\runner\Release'
                } else {
                    'build\windows\arm64\runner\Release'
                }
                Copy-And-Zip -SourceDir $outDir `
                             -StageDir (Join-Path $ContentDir 'win64_demo') `
                             -ZipName "SquaredCircleTycoon_v${ShortVersion}_Win64_Demo.zip"
            }

            'web_demo' {
                Write-Host "`n--- Building Web 4-WEEK DEMO (v$FullVersion) ---" -ForegroundColor Yellow
                flutter build web --release --dart-define=DEMO_MODE=true
                if ($LASTEXITCODE -ne 0) { throw 'Web Demo build failed.' }

                Copy-And-Zip -SourceDir 'build\web' `
                             -StageDir (Join-Path $ContentDir 'web_demo') `
                             -ZipName "SquaredCircleTycoon_v${ShortVersion}_WebDemo.zip"
            }

            'android_apk' {
                Write-Host "`n--- Building Android Release APK (v$FullVersion) ---" -ForegroundColor Yellow
                flutter build apk --release
                if ($LASTEXITCODE -ne 0) { throw 'Android APK build failed.' }
                $dest = Join-Path $DistDir "SquaredCircleTycoon_v${ShortVersion}_Android.apk"
                Copy-Item 'build\app\outputs\flutter-apk\app-release.apk' $dest -Force
                Write-Host "  Output: $dest" -ForegroundColor Green
            }

            'android_aab' {
                Write-Host "`n--- Building Android Play Store AAB (v$FullVersion) ---" -ForegroundColor Yellow
                flutter build appbundle --release
                if ($LASTEXITCODE -ne 0) { throw 'Android AAB build failed.' }
                $dest = Join-Path $DistDir "SquaredCircleTycoon_v${ShortVersion}_Android.aab"
                Copy-Item 'build\app\outputs\bundle\release\app-release.aab' $dest -Force
                Write-Host "  Output: $dest" -ForegroundColor Green
            }

            default {
                throw "Unknown target '$target'. Valid targets: win64_full, win64_demo, web_demo, android_apk, android_aab, all"
            }
        }
    }

    Write-Host "`nAll requested builds completed cleanly! Check steam_release\content\ and steam_release\dist\." -ForegroundColor Green
}
finally {
    Pop-Location
}
