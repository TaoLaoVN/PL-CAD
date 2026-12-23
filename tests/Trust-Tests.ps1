# Kiem thu phan TRUSTEDPATHS cua bo cai (bien dich TrustPathTest.iss, chay tren khoa registry tam)
$ErrorActionPreference = 'Stop'
$iscc = Get-ChildItem "$env:LOCALAPPDATA\Programs","C:\Program Files","C:\Program Files (x86)" -Filter 'Inno*' -Directory -ErrorAction SilentlyContinue |
        ForEach-Object { Get-ChildItem $_.FullName -Filter ISCC.exe -ErrorAction SilentlyContinue } | Select-Object -First 1
$dir = Join-Path $env:TEMP ('pltrust_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $dir | Out-Null
try {
  & $iscc.FullName /Q "/O$dir" (Join-Path $PSScriptRoot 'TrustPathTest.iss')
  if ($LASTEXITCODE) { throw 'Khong bien dich duoc' }
  $out = Join-Path $dir 'out.txt'
  $p = Start-Process (Join-Path $dir 'TrustPathTest.exe') -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES',"/out=`"$out`"" -PassThru
  if (-not $p.WaitForExit(40000)) { $p.Kill(); throw 'Qua thoi gian' }
  $r = @(Get-Content $out)
  $r | Where-Object { $_ -like 'FAIL*' }
  $bad = @($r | Where-Object { $_ -like 'FAIL*' }).Count
  Write-Host "KET QUA: $(@($r | Where-Object { $_ -like 'ok *' }).Count) dat, $bad that bai"
  if ($bad -or $r[-1] -ne 'XONG') { exit 1 }
} finally { Remove-Item $dir -Recurse -Force }
