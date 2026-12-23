# Chay bo kiem thu PhanLop bang AutoCAD Core Console (khong mo giao dien AutoCAD)
$root = Split-Path -Parent $PSScriptRoot
$core = (Get-ChildItem "C:\Program Files\Autodesk\AutoCAD*\accoreconsole.exe" | Sort-Object FullName -Descending | Select-Object -First 1).FullName
if (-not $core) { Write-Error "Khong tim thay accoreconsole.exe"; exit 2 }
$lsp = ($root -replace '\\','/') + '/PhanLop.lsp'
$tst = ($PSScriptRoot -replace "\\","/") + "/PhanLopTest.lsp"
$scr = Join-Path $env:TEMP 'plt.scr'
Set-Content -Path $scr -Encoding ASCII -Value @("(setq *T:TP* (getvar `"TRUSTEDPATHS`"))","(setvar `"TRUSTEDPATHS`" (strcat (getvar `"TRUSTEDPATHS`") `";$($root -replace "\\","/")/...;$($PSScriptRoot -replace "\\","/")/...`"))","(setq *T:ROOT* `"$($root -replace "\\","/")`")","(load `"$lsp`")","(load `"$tst`")","PLTEST","(setvar `"TRUSTEDPATHS`" *T:TP*)","QUIT","Y")
$res = Join-Path $root 'last-result.txt'
Remove-Item $res -ErrorAction SilentlyContinue
& $core /s $scr /l en-US | Out-Host
if (-not (Test-Path $res)) { Write-Host "Khong co file ket qua - test khong chay xong"; exit 2 }
Get-Content $res
if ((Get-Content $res | Select-String 'KET QUA: \d+ dat, 0 that bai')) { exit 0 } else { exit 1 }
