<#
.SYNOPSIS
Creates a clean portable Windows x64 .zip archive of RSCode with the orange VS Code logo.
#>
param(
    [string]$SourceDir = "$env:LOCALAPPDATA\Programs\RSCode",
    [string]$Version = "1.151.0.6"
)

$ErrorActionPreference = "Stop"

if (Get-Process -Name "rscode" -ErrorAction SilentlyContinue) {
    throw "RSCode is currently running. Please close it before building the portable archive."
}

$RepoRoot = Split-Path -Parent $PSScriptRoot
$DistDir = Join-Path $RepoRoot "dist"
$ZipName = "RSCode-$Version-orange-win32-x64.zip"
$ZipPath = Join-Path $DistDir $ZipName
$StageDir = Join-Path $env:TEMP "rscode-portable-stage-$Version"

Write-Host "Verifying orange VS Code icon patches on $SourceDir..."
python (Join-Path $PSScriptRoot "apply-orange-logo.py") --check --target $SourceDir
if ($LASTEXITCODE -ne 0) {
    throw "Source RSCode directory failed orange icon verification."
}

if (Test-Path $StageDir) { Remove-Item $StageDir -Recurse -Force }
if (Test-Path $ZipPath) { Remove-Item $ZipPath -Force }
New-Item -ItemType Directory -Force $StageDir, $DistDir | Out-Null

Write-Host "Copying RSCode files (excluding unins000.* and *.bak)..."
$null = robocopy $SourceDir $StageDir /E /XF unins000.exe unins000.dat *.bak /NFL /NDL /NJH /NJS /NP
if ($LASTEXITCODE -ge 8) {
    throw "robocopy failed with exit code $LASTEXITCODE"
}

Copy-Item (Join-Path $PSScriptRoot "create-shortcuts.ps1") (Join-Path $StageDir "create-shortcuts.ps1")

Write-Host "Compressing portable archive to $ZipPath..."
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory(
    $StageDir,
    $ZipPath,
    [System.IO.Compression.CompressionLevel]::Optimal,
    $false
)

Remove-Item $StageDir -Recurse -Force

$zipInfo = Get-Item $ZipPath
Write-Host ("Created {0} ({1:N2} MB)" -f $zipInfo.FullName, ($zipInfo.Length / 1MB))
