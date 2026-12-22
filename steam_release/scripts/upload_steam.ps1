<#
.SYNOPSIS
    Upload staged Full App and/or 4-Week Demo builds to Steam via SteamPipe (steamcmd).

.DESCRIPTION
    Reads your Steamworks AppIDs / DepotIDs from steam_release/steam_config.local.json
    (copy steam_config.example.json -> steam_config.local.json first), generates resolved
    VDF files in steam_release/output/, verifies staged content exists, and invokes steamcmd.

.EXAMPLE
    # Dry-run preview of the Full App upload (no files uploaded to Steam):
    .\steam_release\scripts\upload_steam.ps1 -Edition full -Preview

    # Upload both Full App and 4-Week Demo builds to Steamworks:
    .\steam_release\scripts\upload_steam.ps1 -Edition both -Description "v1.2.5+6 Wave 1 & 2 release"
#>
[CmdletBinding()]
param(
    [ValidateSet('full', 'demo', 'both')]
    [string]$Edition = 'full',
    [string]$Description = '',
    [switch]$Preview
)

$ErrorActionPreference = 'Stop'

$ScriptDir   = Split-Path -Parent $MyInvocation.MyCommand.Path
$ReleaseRoot = Split-Path -Parent $ScriptDir
$ConfigPath  = Join-Path $ReleaseRoot 'steam_config.local.json'
$ContentDir  = Join-Path $ReleaseRoot 'content'
$OutputDir   = Join-Path $ReleaseRoot 'output'

if (-not (Test-Path $ConfigPath)) {
    throw "Missing $ConfigPath. Copy steam_release\steam_config.example.json to steam_release\steam_config.local.json and fill in your real Steam AppIDs, DepotIDs, and login."
}

$cfg = Get-Content $ConfigPath -Raw | ConvertFrom-Json
if (-not (Test-Path $cfg.steamcmd_path)) {
    throw "steamcmd not found at '$($cfg.steamcmd_path)'. Download Steamworks SDK / steamcmd and set 'steamcmd_path' in steam_config.local.json."
}

if (-not (Test-Path $OutputDir)) { New-Item -ItemType Directory -Path $OutputDir | Out-Null }

function Assert-RealId {
    param([string]$Name, [string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value) -or $Value -match 'YOUR_') {
        throw "Config field '$Name' still has placeholder value '$Value'. Update steam_config.local.json."
    }
}

function Invoke-SteamUpload {
    param([string]$Ed)

    $edCfg = $cfg.$Ed
    Assert-RealId "$Ed.app_id" $edCfg.app_id
    Assert-RealId 'steam_username' $cfg.steam_username

    $depots = @()
    $platforms = @(
        @{ Key = 'win64_depot_id'; Folder = "win64_$Ed"; Exclude = @('*.pdb', '*.ilk', '*.exp', '*.lib', '.gitkeep') },
        @{ Key = 'macos_depot_id'; Folder = "macos_$Ed"; Exclude = @('*.dSYM', '.DS_Store', '.gitkeep') },
        @{ Key = 'linux_depot_id'; Folder = "linux_$Ed"; Exclude = @('.gitkeep') }
    )

    foreach ($p in $platforms) {
        $depotId = $edCfg.($p.Key)
        $stagePath = Join-Path $ContentDir $p.Folder
        $hasFiles = (Test-Path $stagePath) -and ((Get-ChildItem $stagePath -Force | Where-Object { $_.Name -ne '.gitkeep' }).Count -gt 0)

        if ($hasFiles) {
            Assert-RealId "$Ed.$($p.Key)" $depotId
            $depotVdfPath = Join-Path $OutputDir "generated_depot_$($p.Folder).vdf"
            $exclusions = ($p.Exclude | ForEach-Object { "`t`"FileExclusion`" `"$_`"" }) -join "`r`n"
            $depotVdf = @"
"DepotBuild"
{
	"DepotID" "$depotId"
	"ContentRoot" "$stagePath"
	"FileMapping"
	{
		"LocalPath" "*"
		"DepotPath" "."
		"recursive" "1"
	}
$exclusions
}
"@
            Set-Content -Path $depotVdfPath -Value $depotVdf -Encoding UTF8
            $depots += @{ Id = $depotId; Vdf = $depotVdfPath; Folder = $p.Folder }
        }
    }

    if ($depots.Count -eq 0) {
        throw "No staged build files found for '$Ed' under $ContentDir (expected win64_$Ed, macos_$Ed, or linux_$Ed)."
    }

    $descText = if ($Description) { $Description } else { "Squared Circle Tycoon v$($cfg.version) ($Ed)" }
    $previewFlag = if ($Preview) { '1' } else { '0' }
    $setLive = if ($cfg.set_live_branch) { $cfg.set_live_branch } else { '' }
    $depotEntries = ($depots | ForEach-Object { "`t`t`"$($_.Id)`" `"$($_.Vdf)`"" }) -join "`r`n"

    $appVdfPath = Join-Path $OutputDir "generated_app_build_$Ed.vdf"
    $appVdf = @"
"AppBuild"
{
	"AppID" "$($edCfg.app_id)"
	"Desc" "$descText"
	"Preview" "$previewFlag"
	"Local" ""
	"SetLive" "$setLive"
	"ContentRoot" "$ContentDir"
	"BuildOutput" "$OutputDir"
	"Depots"
	{
$depotEntries
	}
}
"@
    Set-Content -Path $appVdfPath -Value $appVdf -Encoding UTF8

    Write-Host "`n=== Uploading Steam [$Ed] (AppID: $($edCfg.app_id), Preview: $previewFlag) ===" -ForegroundColor Yellow
    foreach ($d in $depots) {
        Write-Host "  Depot $($d.Id) <- $($d.Folder)" -ForegroundColor Cyan
    }

    & $cfg.steamcmd_path +login $cfg.steam_username +run_app_build $appVdfPath +quit
    if ($LASTEXITCODE -ne 0) {
        throw "steamcmd exited with code $LASTEXITCODE for edition '$Ed'."
    }
    Write-Host "Steam [$Ed] upload finished!" -ForegroundColor Green
}

if ($Edition -eq 'both') {
    Invoke-SteamUpload 'full'
    Invoke-SteamUpload 'demo'
} else {
    Invoke-SteamUpload $Edition
}
