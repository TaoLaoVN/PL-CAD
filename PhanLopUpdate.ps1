# Cap nhat PhanLop tu GitHub Releases. PhanLop.lsp goi file nay; khong chay truc tiep.
#   -Action check  : kiem tra ngam, ghi so phien ban moi nhat vao %LOCALAPPDATA%\PhanLop\latest.txt
#   -Action update : hoi nguoi dung, tai Setup, doi chieu SHA-256, cho dong AutoCAD roi cai
param([ValidateSet('check','update','none')][string]$Action = 'none', [string]$Current = '0.0.0')
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$repo    = 'TaoLaoVN/PL-CAD'
$dataDir = Join-Path $env:LOCALAPPDATA 'PhanLop'

# Loc du lieu release cua GitHub: chi nhan dung ten file, dung kho, co ma SHA-256.
function Read-Release($rel) {
  if ("$($rel.tag_name)" -notmatch '^v?(\d+\.\d+\.\d+)$') { throw "Số phiên bản không hợp lệ: $($rel.tag_name)" }
  $ver  = $Matches[1]
  $name = "PhanLop-Setup-$ver.exe"
  $asset = @($rel.assets | Where-Object { $_.name -ceq $name })[0]
  if (-not $asset) { throw "Bản $ver chưa có file $name." }
  if ("$($asset.browser_download_url)" -cne "https://github.com/$repo/releases/download/$($rel.tag_name)/$name") { throw 'Địa chỉ tải không đúng kho phát hành.' }
  if ("$($asset.digest)" -notmatch '^sha256:([0-9a-fA-F]{64})$') { throw 'Bản phát hành không có mã SHA-256 để đối chiếu.' }
  [pscustomobject]@{ Version = $ver; Name = $name; Url = $asset.browser_download_url; Sha256 = $Matches[1]; Notes = "$($rel.body)" }
}

function Get-LatestRelease {
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  Read-Release (Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest" -Headers @{ 'User-Agent' = 'PhanLop-Updater' } -TimeoutSec 20)
}

function Save-Latest([string]$ver) {
  New-Item -ItemType Directory -Force -Path $dataDir | Out-Null
  $tmp = Join-Path $dataDir "latest.$PID.tmp"
  [IO.File]::WriteAllText($tmp, "$ver`r`n", [Text.Encoding]::ASCII)
  Move-Item $tmp (Join-Path $dataDir 'latest.txt') -Force
}

function Test-Setup([string]$file, [string]$sha) { (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -eq $sha }

function Get-Setup($rel) {
  New-Item -ItemType Directory -Force -Path $dataDir | Out-Null
  $file = Join-Path $dataDir $rel.Name
  Invoke-WebRequest $rel.Url -OutFile $file -UseBasicParsing -TimeoutSec 300 -Headers @{ 'User-Agent' = 'PhanLop-Updater' }
  if (-not (Test-Setup $file $rel.Sha256)) { Remove-Item -LiteralPath $file -Force; throw 'File tải về không khớp mã SHA-256, đã xóa. Hãy thử lại.' }
  $file
}

function Format-Notes([string]$text) {
  $lines = @($text -split "`r?`n" | Where-Object { $_.Trim() })
  $out = @($lines | Select-Object -First 12 | ForEach-Object { if ($_.Length -gt 160) { $_.Substring(0,157) + '...' } else { $_ } })
  if ($lines.Count -gt 12) { $out += '...' }
  $out -join "`n"
}

function Show-Box([string]$text, [string]$buttons = 'OK', [string]$icon = 'Information') {
  $owner = New-Object Windows.Forms.Form -Property @{ TopMost = $true; ShowInTaskbar = $false }
  try { [Windows.Forms.MessageBox]::Show($owner, $text, 'PhanLop - Cập nhật', $buttons, $icon) } finally { $owner.Dispose() }
}

function Invoke-Update {
  Add-Type -AssemblyName System.Windows.Forms
  $created = $false
  $mutex = New-Object Threading.Mutex($true, 'Local\PhanLopUpdate', [ref]$created)
  if (-not $created) { [void](Show-Box 'Một lượt cập nhật khác đang chạy. Nếu đã tải xong, hãy đóng AutoCAD để cài.'); return }
  try {
    $rel = Get-LatestRelease
    Save-Latest $rel.Version
    if ([version]$rel.Version -le [version]$Current) { [void](Show-Box "Bạn đang dùng bản mới nhất ($Current)."); return }
    $ask = "Đã có bản $($rel.Version) (đang dùng $Current).`n`n$(Format-Notes $rel.Notes)`n`nTải về và cập nhật?"
    if ((Show-Box $ask 'YesNo' 'Question') -ne 'Yes') { return }
    $file = Get-Setup $rel
    if (Get-Process acad -ErrorAction SilentlyContinue) {
      [void](Show-Box "Đã tải xong bản $($rel.Version).`n`nHãy lưu bản vẽ và đóng hết AutoCAD khi thuận tiện. Bộ cài sẽ tự chạy sau đó.")
      $limit = (Get-Date).AddHours(12)
      while (Get-Process acad -ErrorAction SilentlyContinue) {
        if ((Get-Date) -gt $limit) { return }
        Start-Sleep -Seconds 2
      }
    }
    if (-not (Test-Setup $file $rel.Sha256)) { throw 'Bộ cài đã bị thay đổi sau khi tải, không cài.' }
    $p = Start-Process -FilePath $file -ArgumentList '/SILENT','/NORESTART' -PassThru -Wait
    if ($p.ExitCode -ne 0) { throw "Bộ cài báo lỗi (mã $($p.ExitCode))." }
    Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue
    [void](Show-Box "Đã cập nhật PhanLop lên bản $($rel.Version). Mở lại AutoCAD để dùng.")
  } catch {
    [void](Show-Box "Không cập nhật được: $($_.Exception.Message)`n`nCó thể tải tay tại:`nhttps://github.com/$repo/releases/latest" 'OK' 'Warning')
  } finally { $mutex.ReleaseMutex(); $mutex.Dispose() }
}

switch ($Action) {
  'check'  { try { Save-Latest (Get-LatestRelease).Version } catch { exit 1 } }   # khong co mang: im lang
  'update' { Invoke-Update }
}
