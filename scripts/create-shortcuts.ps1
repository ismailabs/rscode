<#
.SYNOPSIS
Creates Desktop and Start Menu shortcuts pointing to rscode.exe in the current folder.
#>
param(
    [string]$AppDir = $PSScriptRoot
)

$ErrorActionPreference = "Stop"
$ExePath = Join-Path $AppDir "rscode.exe"
if (-not (Test-Path $ExePath)) {
    throw "rscode.exe not found in $AppDir"
}

$Shell = New-Object -ComObject WScript.Shell

$DesktopShortcut = Join-Path ([Environment]::GetFolderPath("Desktop")) "RSCode.lnk"
$StartMenuDir = Join-Path ([Environment]::GetFolderPath("Programs")) "RSCode"
New-Item -ItemType Directory -Force $StartMenuDir | Out-Null
$StartMenuShortcut = Join-Path $StartMenuDir "RSCode.lnk"

foreach ($ShortcutPath in @($DesktopShortcut, $StartMenuShortcut)) {
    $Lnk = $Shell.CreateShortcut($ShortcutPath)
    $Lnk.TargetPath = $ExePath
    $Lnk.WorkingDirectory = $AppDir
    $Lnk.IconLocation = "$ExePath,0"
    $Lnk.Description = "RSCode (Orange VS Code Edition)"
    $Lnk.Save()
    Write-Host "Created shortcut: $ShortcutPath"
}
