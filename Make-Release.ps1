# Dong goi ban phat hanh: tao bundle trong dist\ roi bien dich Setup.exe bang Inno Setup.
# Chay: powershell -ExecutionPolicy Bypass -File D:\New\Make-Release.ps1
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$dist = Join-Path $here 'dist\PhanLop.bundle'
if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }
& (Join-Path $here 'Build-Ribbon.ps1') -Dest $dist
$iscc = Get-ChildItem "$env:LOCALAPPDATA\Programs","C:\Program Files","C:\Program Files (x86)" -Filter 'Inno*' -Directory -ErrorAction SilentlyContinue |
        ForEach-Object { Get-ChildItem $_.FullName -Filter ISCC.exe -ErrorAction SilentlyContinue } | Select-Object -First 1
if (-not $iscc) { throw 'Khong tim thay Inno Setup (ISCC.exe).' }
& $iscc.FullName (Join-Path $here 'PhanLop.iss')
Get-ChildItem (Join-Path $here 'release') | Select-Object Name, Length
