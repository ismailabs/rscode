<#
.SYNOPSIS
Builds the single-file Windows x64 Inno Setup installer (dist\rscode.exe) with the orange VS Code logo.
#>
param(
    [string]$SourceDir = "",
    [string]$Version = "1.151.0.6"
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$DistDir = Join-Path $RepoRoot "dist"
$IssPath = Join-Path $PSScriptRoot "rscode-installer.iss"
$OutExe = Join-Path $DistDir "rscode.exe"
$StageDir = Join-Path $env:TEMP "rscode-installer-stage-$Version"

# Locate Inno Setup compiler
$IsccCandidates = @(
    (Get-Command "iscc.exe" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue),
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
    "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
    "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
) | Where-Object { $_ -and (Test-Path $_) }

$Iscc = $IsccCandidates | Select-Object -First 1
if (-not $Iscc) {
    throw "Inno Setup 6 (ISCC.exe) not found. Install via: winget install --id JRSoftware.InnoSetup -e"
}

if (Test-Path $StageDir) { Remove-Item $StageDir -Recurse -Force }
New-Item -ItemType Directory -Force $StageDir, $DistDir | Out-Null

try {
    if ($SourceDir -and (Test-Path $SourceDir)) {
        Write-Host "Staging files from $SourceDir..."
        $null = robocopy $SourceDir $StageDir /E /XF unins000.exe unins000.dat *.bak create-shortcuts.ps1 /NFL /NDL /NJH /NJS /NP
        if ($LASTEXITCODE -ge 8) { throw "robocopy failed with exit code $LASTEXITCODE" }
    } elseif (Test-Path "$env:LOCALAPPDATA\Programs\RSCode\rscode.exe") {
        $LocalInstall = "$env:LOCALAPPDATA\Programs\RSCode"
        Write-Host "Staging files from $LocalInstall..."
        $null = robocopy $LocalInstall $StageDir /E /XF unins000.exe unins000.dat *.bak create-shortcuts.ps1 /NFL /NDL /NJH /NJS /NP
        if ($LASTEXITCODE -ge 8) { throw "robocopy failed with exit code $LASTEXITCODE" }
    } else {
        $FallbackZip = Get-ChildItem $DistDir -Filter "RSCode-*.zip" -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $FallbackZip) {
            throw "No -SourceDir, local RSCode install, or fallback .zip found in $DistDir"
        }
        Write-Host "Staging files from archive $($FallbackZip.FullName)..."
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [System.IO.Compression.ZipFile]::ExtractToDirectory($FallbackZip.FullName, $StageDir)
        Get-ChildItem $StageDir -Include "unins000.exe","unins000.dat","*.bak","create-shortcuts.ps1" -File -ErrorAction SilentlyContinue | Remove-Item -Force
    }

    Write-Host "Verifying orange VS Code icon patches on staged build..."
    python (Join-Path $PSScriptRoot "apply-orange-logo.py") --check --target $StageDir
    if ($LASTEXITCODE -ne 0) {
        throw "Staged RSCode build failed orange icon verification."
    }

    if (Test-Path $OutExe) { Remove-Item $OutExe -Force }

    Write-Host "Compiling Windows installer with Inno Setup ($Iscc)..."
    & $Iscc "/DSourceDir=$StageDir" "/DAppVersion=$Version" $IssPath
    if ($LASTEXITCODE -ne 0) {
        throw "ISCC.exe failed with exit code $LASTEXITCODE"
    }

    $exeInfo = Get-Item $OutExe
    Write-Host ("Created {0} ({1:N2} MB)" -f $exeInfo.FullName, ($exeInfo.Length / 1MB))
}
finally {
    if (Test-Path $StageDir) { Remove-Item $StageDir -Recurse -Force -ErrorAction SilentlyContinue }
}
