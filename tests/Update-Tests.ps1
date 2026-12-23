# Kiem thu PhanLopUpdate.ps1. Khong mo hop thoai, khong chay bo cai.
# -Online: them phan goi GitHub that va tai Setup vao thu muc tam.
param([switch]$Online)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'PhanLopUpdate.ps1') -Action none
$dataDir = Join-Path $env:TEMP ('plupd_' + [guid]::NewGuid().ToString('N'))
$script:ok = 0; $script:bad = 0
function Check($name, $cond) { if ($cond) { $script:ok++ } else { $script:bad++; Write-Host "FAIL: $name" } }
function Fails($sb) { try { [void](& $sb); $false } catch { $true } }
function Rel($tag = 'v2.9.0', $name = 'PhanLop-Setup-2.9.0.exe', $url = 'https://github.com/TaoLaoVN/PL-CAD/releases/download/v2.9.0/PhanLop-Setup-2.9.0.exe', $dig = ('sha256:' + 'a' * 64)) {
  [pscustomobject]@{ tag_name = $tag; body = 'x'; assets = @([pscustomobject]@{ name = $name; browser_download_url = $url; digest = $dig }) } }
try {
  Check 'release hop le' ((Read-Release (Rel)).Version -eq '2.9.0')
  Check 'ma SHA-256' ((Read-Release (Rel)).Sha256 -eq ('a' * 64))
  Check 'tag sai' (Fails { Read-Release (Rel -tag 'v2.9.0-beta') })
  Check 'ten file sai' (Fails { Read-Release (Rel -name 'khac.exe') })
  Check 'dia chi tai la' (Fails { Read-Release (Rel -url 'https://example.com/PhanLop-Setup-2.9.0.exe') })
  Check 'thieu SHA-256' (Fails { Read-Release (Rel -dig '') })
  Check 'cat ghi chu dai' (@((Format-Notes ((1..40 | ForEach-Object { 'y' * 300 }) -join "`n")) -split "`n").Count -eq 13)
  Save-Latest '2.9.0'
  Check 'latest.txt' ((Get-Content (Join-Path $dataDir 'latest.txt')) -eq '2.9.0')
  Check 'SHA-256 khong khop' (-not (Test-Setup (Join-Path $dataDir 'latest.txt') ('a' * 64)))
  if ($Online) {
    $r = Get-LatestRelease; Write-Host "GitHub: $($r.Version)"
    Check 'tai va doi chieu' (Test-Path (Get-Setup $r))
    $r.Sha256 = 'b' * 64
    Check 'sai ma thi bao loi' (Fails { Get-Setup $r })
    Check 'sai ma thi xoa file' (-not (Test-Path (Join-Path $dataDir $r.Name)))
  }
} finally { if (Test-Path $dataDir) { Remove-Item $dataDir -Recurse -Force } }
Write-Host "KET QUA: $script:ok dat, $script:bad that bai"
if ($script:bad) { exit 1 }
