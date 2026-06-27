#!/usr/bin/env pwsh
#Requires -Version 5.1

<#
.SYNOPSIS
    Digital Forensics Lab — Windows Dependency Installer
.DESCRIPTION
    Installs tools needed for the digital-forensics-lab on Windows.
    Supports winget (default) and chocolatey (fallback).
#>

$ErrorActionPreference = "Stop"
$Info = "[*]"
$Check = "[✓]"
$Warn = "[!]"
$Fail = "[✗]"

Write-Host "$Info Digital Forensics Lab — Installing dependencies for Windows" -ForegroundColor Cyan
Write-Host ""

# --- Helper: Install via winget ---
function Install-WithWinget {
    param([string]$PackageId, [string]$ToolName)
    Write-Host "$Info Installing $ToolName via winget..." -ForegroundColor Yellow
    $result = winget install --id $PackageId --silent --accept-package-agreements --accept-source-agreements 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "$Check $ToolName installed" -ForegroundColor Green
    } else {
        Write-Host "$Warn Failed to install $ToolName via winget" -ForegroundColor Red
    }
}

# --- Helper: Install via choco ---
function Install-WithChoco {
    param([string]$PackageName, [string]$ToolName)
    if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
        Write-Host "$Warn chocolatey not found. Install from https://chocolatey.org/install" -ForegroundColor Red
        return
    }
    Write-Host "$Info Installing $ToolName via chocolatey..." -ForegroundColor Yellow
    choco install $PackageName -y --force 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "$Check $ToolName installed" -ForegroundColor Green
    } else {
        Write-Host "$Warn Failed to install $ToolName via chocolatey" -ForegroundColor Red
    }
}

# --- Detect package manager ---
$PkgMgr = if (Get-Command winget -ErrorAction SilentlyContinue) { "winget" } else { "choco" }
Write-Host "$Info Package manager detected: $PkgMgr" -ForegroundColor Cyan

# --- Install tools ---

# 1. ExifTool
if (-not (Get-Command exiftool -ErrorAction SilentlyContinue)) {
    if ($PkgMgr -eq "winget") { Install-WithWinget -PackageId "ExifTool.ExifTool" -ToolName "exiftool" }
    else { Install-WithChoco -PackageName "exiftool" -ToolName "exiftool" }
} else { Write-Host "$Check exiftool already installed" -ForegroundColor Green }

# 2. binwalk (via pip — Python 3 required)
if (-not (Get-Command binwalk -ErrorAction SilentlyContinue)) {
    if (Get-Command python3 -ErrorAction SilentlyContinue) {
        Write-Host "$Info Installing binwalk via pip..." -ForegroundColor Yellow
        python3 -m pip install --user binwalk 2>&1 | Out-Null
        Write-Host "$Check binwalk installed" -ForegroundColor Green
    } elseif (Get-Command python -ErrorAction SilentlyContinue) {
        Write-Host "$Info Installing binwalk via pip..." -ForegroundColor Yellow
        python -m pip install --user binwalk 2>&1 | Out-Null
        Write-Host "$Check binwalk installed" -ForegroundColor Green
    } else {
        Write-Host "$Warn Python not found — install Python 3 from python.org, then run: pip install binwalk" -ForegroundColor Red
    }
} else { Write-Host "$Check binwalk already installed" -ForegroundColor Green }

# 3. Sysinternals strings (for 'strings' command)
if (-not (Get-Command strings -ErrorAction SilentlyContinue)) {
    if ($PkgMgr -eq "winget") { Install-WithWinget -PackageId "Microsoft.Sysinternals" -ToolName "Sysinternals (strings)" }
    else { Install-WithChoco -PackageName "sysinternals" -ToolName "Sysinternals (strings)" }

    # Add Sysinternals to PATH if needed
    $sysinternalsPath = "$env:ProgramFiles\Sysinternals"
    if (Test-Path "$sysinternalsPath\strings64.exe") {
        $currentPath = [Environment]::GetEnvironmentVariable("PATH", "User")
        if ($currentPath -notlike "*$sysinternalsPath*") {
            [Environment]::SetEnvironmentVariable("PATH", "$currentPath;$sysinternalsPath", "User")
            $env:Path += ";$sysinternalsPath"
            Write-Host "$Check strings added to PATH" -ForegroundColor Green
        }
    }
} else { Write-Host "$Check strings already installed" -ForegroundColor Green }

# 4. hexedit — no native Windows equivalent
Write-Host "$Warn hexedit is Linux-only. On Windows, use a hex editor like HxD (free) or 010 Editor." -ForegroundColor Yellow

# --- Verify tools ---
Write-Host ""
Write-Host "=== Verification ===" -ForegroundColor Cyan
$tools = @("exiftool", "strings")
foreach ($tool in $tools) {
    if (Get-Command $tool -ErrorAction SilentlyContinue) {
        Write-Host "$Check $tool — available" -ForegroundColor Green
    } else {
        Write-Host "$Warn $tool — not found" -ForegroundColor Red
    }
}

# --- Built-in equivalent tools (no install needed) ---
Write-Host ""
Write-Host "=== Built-in PowerShell Equivalents ===" -ForegroundColor Cyan
Write-Host " Linux command    | PowerShell equivalent"
Write-Host "------------------+-------------------------------"
Write-Host " base64 -d file   | [Convert]::FromBase64String((Get-Content file -Raw))"
Write-Host " md5sum file      | Get-FileHash file -Algorithm MD5"
Write-Host " strings          | Select-String -Path file -Pattern '...'"
Write-Host " grep             | Select-String -Path file -Pattern 'regex'"
Write-Host " xxd              | Format-Hex file"
Write-Host " dd               | No direct equivalent"

Write-Host ""
Write-Host "$Check Setup complete!" -ForegroundColor Green
Write-Host "$Info For hex editing on Windows, download HxD: https://mh-nexus.de/en/hxd/" -ForegroundColor Cyan
Write-Host "$Info For binwalk, ensure Python is installed: https://python.org" -ForegroundColor Cyan
