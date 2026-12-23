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
  # cai dat: thay cac ham cham vao may that bang ban gia
  $bundle = Join-Path $dataDir 'bundle'; New-Item -ItemType Directory -Force -Path (Join-Path $bundle 'Contents') | Out-Null
  $held = Join-Path $bundle 'Contents\PhanLop.lsp'; Set-Content $held 'x'
  Check 'file khong khoa' (Test-FilesFree)
  $h = [IO.File]::Open($held, 'Open', 'Read', 'Read')
  try { Check 'file bi khoa' (-not (Test-FilesFree)) } finally { $h.Dispose() }
  $fake = Join-Path $dataDir 'setup.bin'; Set-Content $fake 'setup'
  $rel = [pscustomobject]@{ Version = '9.9.9'; Sha256 = (Get-FileHash $fake).Hash }
  function Test-CadOpen { $script:cad }
  function Test-FilesFree { $script:free }
  function Wait-CadClosed { $script:log += 'wait '; $script:closes }
  function Show-Box { $script:log += 'box ' }
  function Start-Setup($f) { $script:log += 'setup '; $c = $script:codes[0]; $script:codes = @($script:codes | Select-Object -Skip 1); $c }
  function Run($cad, $free, $codes, $closes = $true) {
    $script:cad = $cad; $script:free = $free; $script:codes = @($codes); $script:closes = $closes; $script:log = ''
    $r = try { Install-Setup $rel $fake } catch { 'loi' }
    "$r | $($script:log.Trim())" }
  Check 'AutoCAD dong: cai ngay' ((Run $false $true 0) -eq 'closed | setup')
  Check 'AutoCAD mo: cai ngay, khong cho' ((Run $true $true 0) -eq 'live | setup')
  Check 'file khoa: cho dong roi cai' ((Run $true $false 0) -eq 'closed | box wait setup')
  Check 'cai khi mo bi loi: cho dong roi cai lai' ((Run $true $true @(5, 0)) -eq 'closed | setup box wait setup')
  Check 'cho qua lau: khong cai' ((Run $true $false 0 $false) -eq 'timeout | box wait')
  Check 'bo cai loi: bao loi' ((Run $false $true 5) -eq 'loi | setup')
  $rel.Sha256 = 'c' * 64
  Check 'file bi doi: khong chay bo cai' ((Run $true $true 0) -eq 'loi | box wait')
  Check 'thong bao: PLRELOAD' ((Get-DoneText '9.9.9' 'live' $false) -match 'PLRELOAD' -and (Get-DoneText '9.9.9' 'live' $false) -notmatch 'ribbon')
  Check 'thong bao: ribbon doi' ((Get-DoneText '9.9.9' 'live' $true) -match 'ribbon')
  $dist = Join-Path $root 'dist\PhanLop.bundle'
  if (Test-Path $dist) { $bundle = $dist; Check 'doc noi dung ribbon' ((Get-RibbonText) -match 'PLUPDATE') }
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
