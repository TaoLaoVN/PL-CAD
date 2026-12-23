# Cai dat PhanLop thanh plugin AutoCAD (bundle): tu nap LISP + tab Ribbon "Phan Lop".
# Chay: powershell -ExecutionPolicy Bypass -File D:\New\Build-Ribbon.ps1
# File nay chi chua ky tu ASCII; tieng Viet dung thuc the XML (&#...;).
param([string]$Dest = '')
$ErrorActionPreference = 'Stop'
$ver = '2.8.0'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$src    = Split-Path -Parent $MyInvocation.MyCommand.Path
if ($Dest -eq '') { $Dest = Join-Path $env:APPDATA 'Autodesk\ApplicationPlugins\PhanLop.bundle' }
$bundle = $Dest
$cont   = Join-Path $bundle 'Contents'
$utf8   = New-Object System.Text.UTF8Encoding($false)
New-Item -ItemType Directory -Force -Path $cont | Out-Null

Copy-Item (Join-Path $src 'PhanLop.lsp') $cont -Force
Copy-Item (Join-Path $src 'PhanLop.dcl') $cont -Force
Copy-Item (Join-Path $src 'PhanLopUpdate.ps1') $cont -Force

# ---------- PackageContents.xml ----------
$pkg = @"
<?xml version="1.0" encoding="utf-8"?>
<ApplicationPackage SchemaVersion="1.0" AppVersion="$ver" Name="PhanLop" Description="Phan lop dat dap - AutoLISP + Ribbon"
  ProductCode="{6F1C2B7A-3D54-4E8B-9A10-5C2E7B9D4A11}" UpgradeCode="{A3D8E5C1-7B26-4F09-8E43-1D6C9A2B5F77}">
  <CompanyDetails Name="PhanLop" />
  <RuntimeRequirements OS="Win64" Platform="AutoCAD*" SeriesMin="R19.0" SupportPath="./Contents" />
  <Components>
    <ComponentEntry AppName="PhanLopLisp" Version="$ver" ModuleName="./Contents/PhanLop.lsp" AppDescription="PhanLop LISP" LoadOnAutoCADStartup="True" />
    <ComponentEntry AppName="PhanLopRibbon" Version="$ver" ModuleName="./Contents/PhanLop.cuix" AppDescription="PhanLop Ribbon" LoadOnAutoCADStartup="True" />
  </Components>
</ApplicationPackage>
"@
[IO.File]::WriteAllText((Join-Path $bundle 'PackageContents.xml'), $pkg, $utf8)

# ---------- Icons ----------
function New-Icon([int]$size, [string]$kind) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.Clear([System.Drawing.Color]::Transparent)
  $s = $size / 32.0
  $cols = @('#8B5E3C','#C49A6C','#8B5E3C','#C49A6C')
  for ($i = 0; $i -lt 4; $i++) {
    $b = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml($cols[$i]))
    $g.FillRectangle($b, [int](3*$s), [int]((4 + $i*6)*$s), [int](26*$s), [int](5*$s))
  }
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(40,40,40)), ([single][Math]::Max(1,2*$s))
  $g.DrawRectangle($pen, [int](3*$s), [int](4*$s), [int](26*$s), [int](23*$s))
  if ($kind -eq 'q') {   # tia chop = chay nhanh
    $pts = @(
      [System.Drawing.PointF]::new([single](18*$s), [single](2*$s)), [System.Drawing.PointF]::new([single](10*$s), [single](17*$s)),
      [System.Drawing.PointF]::new([single](16*$s), [single](17*$s)), [System.Drawing.PointF]::new([single](13*$s), [single](30*$s)),
      [System.Drawing.PointF]::new([single](24*$s), [single](13*$s)), [System.Drawing.PointF]::new([single](17*$s), [single](13*$s)))
    $g.FillPolygon([System.Drawing.Brushes]::Gold, $pts)
    $g.DrawPolygon($pen, $pts)
  }
  if ($kind -eq 'r') {   # dau X = khoi phuc
    $rp = New-Object System.Drawing.Pen ([System.Drawing.Color]::Firebrick), ([single][Math]::Max(1.5,3*$s))
    $g.DrawLine($rp, 10*$s, 10*$s, 24*$s, 24*$s); $g.DrawLine($rp, 24*$s, 10*$s, 10*$s, 24*$s)
  }
  if ($kind -eq 'h') {   # cay/co = huu co: la xanh tren mat dat
    $gp = New-Object System.Drawing.Pen ([System.Drawing.Color]::ForestGreen), ([single][Math]::Max(1.5,3*$s))
    $g.DrawLine($gp, 16*$s, 26*$s, 16*$s, 10*$s); $g.DrawLine($gp, 16*$s, 18*$s, 9*$s, 11*$s); $g.DrawLine($gp, 16*$s, 15*$s, 23*$s, 8*$s)
  }
  if ($kind -eq 'd') {   # mui ten xuong = dao
    $dp = New-Object System.Drawing.Pen ([System.Drawing.Color]::Firebrick), ([single][Math]::Max(1.5,3*$s))
    $g.DrawLine($dp, 16*$s, 6*$s, 16*$s, 24*$s); $g.DrawLine($dp, 9*$s, 17*$s, 16*$s, 25*$s); $g.DrawLine($dp, 23*$s, 17*$s, 16*$s, 25*$s)
  }
  if ($kind -eq 'a') {   # mat duong nhua = ao duong
    $g.FillRectangle([System.Drawing.Brushes]::DimGray, [int](3*$s), [int](4*$s), [int](26*$s), [int](6*$s))
    $wp = New-Object System.Drawing.Pen ([System.Drawing.Color]::White), ([single][Math]::Max(1,2*$s))
    $g.DrawLine($wp, 7*$s, 7*$s, 13*$s, 7*$s); $g.DrawLine($wp, 18*$s, 7*$s, 24*$s, 7*$s)
  }
  if ($kind -eq 'u') {   # mat cat muong hinh thang
    $up = New-Object System.Drawing.Pen ([System.Drawing.Color]::RoyalBlue), ([single][Math]::Max(1.5,3*$s))
    $g.DrawLines($up, [System.Drawing.PointF[]]@([System.Drawing.PointF]::new([single](5*$s),[single](9*$s)), [System.Drawing.PointF]::new([single](12*$s),[single](23*$s)), [System.Drawing.PointF]::new([single](20*$s),[single](23*$s)), [System.Drawing.PointF]::new([single](27*$s),[single](9*$s))))
  }
  if ($kind -eq 'c') {   # mui ten xuong vach ngang = tai ban moi
    $cp = New-Object System.Drawing.Pen ([System.Drawing.Color]::ForestGreen), ([single][Math]::Max(1.5,3*$s))
    $g.DrawLine($cp, 16*$s, 5*$s, 16*$s, 19*$s); $g.DrawLine($cp, 10*$s, 13*$s, 16*$s, 20*$s); $g.DrawLine($cp, 22*$s, 13*$s, 16*$s, 20*$s); $g.DrawLine($cp, 8*$s, 25*$s, 24*$s, 25*$s)
  }
  $g.Dispose(); return $bmp
}
$tmp = Join-Path $env:TEMP ('pl_cuix_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
foreach ($k in 'm','q','r','h','d','a','u','c') { foreach ($sz in 16,32) {
  $b = New-Icon $sz $k; $b.Save((Join-Path $tmp "PL_${k}_$sz.png"), [System.Drawing.Imaging.ImageFormat]::Png); $b.Dispose() } }

# ---------- CUIx parts ----------
$hdr = @'
<?xml version="1.0"?>
<!--
Warning! Do not edit the contents of this file.
-->

'@
$ns = 'xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"'
$rev = '<ModifiedRev MajorVersion="19" MinorVersion="1" UserVersion="0" />'

function Macro($uid, $xls, $name, $cmd, $help, $k) {
@"
    <MenuMacro UID="$uid">
      <Macro type="Any">
        <Revision MajorVersion="16" MinorVersion="2" UserVersion="0" />
        $rev
        <Name xlate="true" UID="$xls">$name</Name>
        <Command>^C^C_$cmd</Command>
        <HelpString xlate="true" UID="${xls}H">$help</HelpString>
        <SmallImage Name="PL_${k}_16.png" />
        <LargeImage Name="PL_${k}_32.png" />
        <CLICommand xlate="true" UID="${xls}C">$cmd</CLICommand>
      </Macro>
    </MenuMacro>
"@
}
function Btn($uid, $mm, $text, $key) {
@"
        <RibbonCommandButton UID="$uid" Id="AcRibbonCommandButton" Text="$text" ButtonStyle="LargeWithText" MenuMacroID="$mm" KeyTip="$key">
          $rev
        </RibbonCommandButton>
"@
}
$tM = 'Ph&#226;n l&#7899;p'; $tQ = 'Ch&#7841;y nhanh'; $tR = 'Kh&#244;i ph&#7909;c'; $tH = 'V&#233;t h&#7919;u c&#417;'; $tA = '&#193;o &#273;&#432;&#7901;ng'; $tD = '&#272;&#224;o n&#7873;n &#273;&#432;&#7901;ng'; $tU = 'S&#7889; li&#7879;u m&#432;&#417;ng'; $tC = 'C&#7853;p nh&#7853;t'
$menuGroup = $hdr + "<MenuGroup $ns Name=`"PHANLOP`" DisplayName=`"PHANLOP`">`n  <MacroGroup Name=`"PhanLopMacros`" Citizen=`"A`">`n" +
  (Macro 'MM_190_PL001' 'XLS_190_PL001' $tM 'PHANLOP' 'M&#7903; h&#7897;p tho&#7841;i ph&#226;n l&#7899;p &#273;&#7845;t &#273;&#7855;p (PHANLOP / PLP)' 'm') + "`n" +
  (Macro 'MM_190_PL002' 'XLS_190_PL002' $tQ 'PLQ' 'Ch&#7841;y nhanh theo c&#7845;u h&#236;nh g&#7847;n nh&#7845;t (PLQ)' 'q') + "`n" +
  (Macro 'MM_190_PL003' 'XLS_190_PL003' $tR 'PLRESET' 'Kh&#244;i ph&#7909;c c&#7845;u h&#236;nh m&#7863;c &#273;&#7883;nh (PLRESET)' 'r') + "`n" +
  (Macro 'MM_190_PL004' 'XLS_190_PL004' $tH 'PLHUUCO' 'T&#237;nh ph&#7841;m vi v&#233;t h&#7919;u c&#417; nhi&#7873;u m&#7863;t c&#7855;t (PLHUUCO)' 'h') + "`n" +
  (Macro 'MM_190_PL005' 'XLS_190_PL005' $tD 'PLDAONEN' 'T&#237;nh ph&#7841;m vi &#273;&#224;o n&#7873;n &#273;&#432;&#7901;ng nhi&#7873;u m&#7863;t c&#7855;t, hatch ANSI31 (PLDAONEN)' 'd') + "`n" +
  (Macro 'MM_190_PL006' 'XLS_190_PL006' $tA 'PLAODUONG' 'Chia l&#7899;p s&#7887;i &#273;&#7887;, c&#7845;p ph&#7889;i &#273;&#225; d&#259;m v&#224; th&#7889;ng k&#234; (PLAODUONG)' 'a') + "`n" +
  (Macro 'MM_190_PL007' 'XLS_190_PL007' $tU 'PLMUONG' 'Xu&#7845;t CSV 2 &#273;i&#7875;m c&#7841;nh &#273;&#225;y + 2 &#273;i&#7875;m c&#7841;nh &#273;&#7881;nh h&#7889; &#273;&#224;o t&#7915; MCN m&#432;&#417;ng (PLMUONG)' 'u') + "`n" +
  (Macro 'MM_190_PL008' 'XLS_190_PL008' $tC 'PLUPDATE' 'Ki&#7875;m tra v&#224; c&#7853;p nh&#7853;t b&#7843;n m&#7899;i t&#7915; GitHub (PLUPDATE)' 'c') +
  "`n  </MacroGroup>`n</MenuGroup>`n"

$ribbon = $hdr + @"
<RibbonRoot>
  <RibbonPanelSourceCollection $ns>
    <RibbonPanelSource UID="RBN_190_PL010" Text="&#272;&#432;&#7901;ng GT" HiddenInEditor="false">
      $rev
      <Name xlate="true" UID="XLS_190_PL010">PhanLop - Panel</Name>
      <RibbonRow UID="RBN_190_PL011">
        $rev
$(Btn 'RBN_190_PL012' 'MM_190_PL001' $tM 'P')
$(Btn 'RBN_190_PL013' 'MM_190_PL002' $tQ 'Q')
$(Btn 'RBN_190_PL014' 'MM_190_PL003' $tR 'R')
$(Btn 'RBN_190_PL016' 'MM_190_PL004' $tH 'H')
$(Btn 'RBN_190_PL017' 'MM_190_PL005' $tD 'D')
$(Btn 'RBN_190_PL018' 'MM_190_PL006' $tA 'A')
      </RibbonRow>
      <RibbonPanelBreak UID="RBN_190_PL015" Id="AcRibbonPanelBreak">
        $rev
      </RibbonPanelBreak>
    </RibbonPanelSource>
    <RibbonPanelSource UID="RBN_190_PL030" Text="C&#7889;ng ngang" HiddenInEditor="false">
      $rev
      <Name xlate="true" UID="XLS_190_PL030">PhanLop - Cong ngang</Name>
      <RibbonRow UID="RBN_190_PL031">
        $rev
$(Btn 'RBN_190_PL019' 'MM_190_PL007' $tU 'U')
      </RibbonRow>
      <RibbonPanelBreak UID="RBN_190_PL032" Id="AcRibbonPanelBreak">
        $rev
      </RibbonPanelBreak>
    </RibbonPanelSource>
    <RibbonPanelSource UID="RBN_190_PL040" Text="H&#7895; tr&#7907;" HiddenInEditor="false">
      $rev
      <Name xlate="true" UID="XLS_190_PL040">PhanLop - Ho tro</Name>
      <RibbonRow UID="RBN_190_PL041">
        $rev
$(Btn 'RBN_190_PL043' 'MM_190_PL008' $tC 'C')
      </RibbonRow>
      <RibbonPanelBreak UID="RBN_190_PL042" Id="AcRibbonPanelBreak">
        $rev
      </RibbonPanelBreak>
    </RibbonPanelSource>
  </RibbonPanelSourceCollection>
  <RibbonTabSourceCollection>
    <RibbonTabSource Text="Ph&#226;n L&#7899;p" UID="RBN_190_PL020" KeyTip="PL">
      $rev
      <Name xlate="true" UID="XLS_190_PL020">PhanLop - Tab</Name>
      <RibbonPanelSourceReference UID="RBN_190_PL021" PanelId="RBN_190_PL010" ResizeStyle="Default">
        $rev
      </RibbonPanelSourceReference>
      <RibbonPanelSourceReference UID="RBN_190_PL033" PanelId="RBN_190_PL030" ResizeStyle="Default">
        $rev
      </RibbonPanelSourceReference>
      <RibbonPanelSourceReference UID="RBN_190_PL044" PanelId="RBN_190_PL040" ResizeStyle="Default">
        $rev
      </RibbonPanelSourceReference>
    </RibbonTabSource>
  </RibbonTabSourceCollection>
</RibbonRoot>
"@

# workspace: tu hien tab trong "Drafting & Annotation" (cung UID/ten voi workspace chinh de gop vao)
$wsRoot = $hdr + @"
<WorkspaceRoot $ns>
  <Workspace StartOn="ignore" ScrollBars="ignore" ScreenMenus="ignore" StatusBar="ignore" NavigationBar="ignore" MenuBar="ignore" LayoutModelTabs="ignore" UID="WS_Anno2DDraft">
    $rev
    <Name xlate="true" UID="XLS_PL_WS01">Drafting &amp; Annotation</Name>
    <WSRibbonRoot AutoHideMode="None" LockMode="None" ShowPanelTitleInHorizontalOrientation="true" ShowPanelTitleInVerticalOrientation="true">
      $rev
      <WSRibbonTabSourceReference MenuGroup="PHANLOP" TabId="RBN_190_PL020" Show="true" IsActive="false" UID="WSR_PL_0001">
        $rev
      </WSRibbonTabSourceReference>
    </WSRibbonRoot>
  </Workspace>
</WorkspaceRoot>
"@

$header = $hdr + "<CustSection $ns>`n  <FileVersion MajorVersion=`"0`" MinorVersion=`"6`" IncrementalVersion=`"1`" UserVersion=`"0`" />`n  <Header>`n    <CommonConfiguration>`n      <CommonItems>`n        $rev`n      </CommonItems>`n    </CommonConfiguration>`n  </Header>`n</CustSection>`n"
function Empty($root) { $hdr + "<$root $ns />`n" }

$parts = [ordered]@{
  'Header.cui' = $header; 'MenuGroup.cui' = $menuGroup; 'RibbonRoot.cui' = $ribbon
  'LSPFiles.cui' = (Empty 'LSPFiles'); 'ToolbarRoot.cui' = (Empty 'ToolbarRoot'); 'PopMenuRoot.cui' = (Empty 'PopMenuRoot')
  'QuickAccessToolbarRoot.cui' = (Empty 'QuickAccessToolbarRoot'); 'QuickPropertiesRoot.cui' = (Empty 'QuickPropertiesRoot')
  'RolloverTooltipRoot.cui' = (Empty 'RolloverTooltipRoot'); 'ScreenMenuRoot.cui' = (Empty 'ScreenMenuRoot')
  'TabletMenuRoot.cui' = (Empty 'TabletMenuRoot'); 'ToolPanelRoot.cui' = (Empty 'ToolPanelRoot')
  'WorkspaceRoot.cui' = $wsRoot; 'AcceleratorRoot.cui' = (Empty 'AcceleratorRoot')
  'DoubleClickRoot.cui' = (Empty 'DoubleClickRoot'); 'ImageMenuRoot.cui' = (Empty 'ImageMenuRoot')
  'MouseButtonRoot.cui' = (Empty 'MouseButtonRoot'); 'OverrideRoot.cui' = (Empty 'OverrideRoot')
  'PanelSetRoot.cui' = (Empty 'PanelSetRoot'); 'DigitizerButtonRoot.cui' = (Empty 'DigitizerButtonRoot')
}
# kiem tra XML hop le truoc khi dong goi
foreach ($k in $parts.Keys) { $x = New-Object Xml.XmlDocument; $x.LoadXml($parts[$k]) }

$images = Get-ChildItem $tmp -Filter *.png | Select-Object -ExpandProperty Name
$now = (Get-Date).ToString('o')
$info = '<?xml version="1.0" encoding="utf-8"?>' + "`n<MenuPackageParts>`n"
foreach ($n in @($parts.Keys) + $images) { $info += "  <PartData PartData_Name=`"/$n`" PartData_Modified=`"$now`" />`n" }
$info += "  <PartData PartData_Name=`"/Menu_Package_Info.xml`" PartData_Modified=`"$now`" />`n</MenuPackageParts>`n"
$ct = '<?xml version="1.0" encoding="utf-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="cui" ContentType="text/xml" /><Default Extension="png" ContentType="image/png" /><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml" /><Default Extension="xml" ContentType="text/xml" /></Types>'
$rels = '<?xml version="1.0" encoding="utf-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
$i = 0
foreach ($n in $parts.Keys) { $rels += "<Relationship Type=`"CUI`" Target=`"/$n`" Id=`"Rpl$('{0:x4}' -f $i++)`" />" }
foreach ($n in $images)     { $rels += "<Relationship Type=`"Image`" Target=`"/$n`" Id=`"Rpl$('{0:x4}' -f $i++)`" />" }
$rels += '</Relationships>'

$cuix = Join-Path $cont 'PhanLop.cuix'
if (Test-Path $cuix) { Remove-Item $cuix -Force }
$zip = [IO.Compression.ZipFile]::Open($cuix, 'Create')
function AddText($name, $text) {
  $e = $zip.CreateEntry($name); $s = $e.Open(); $b = $utf8.GetBytes($text); $s.Write($b, 0, $b.Length); $s.Dispose() }
AddText '[Content_Types].xml' $ct
AddText '_rels/.rels' $rels
AddText 'Menu_Package_Info.xml' $info
foreach ($k in $parts.Keys) { AddText $k $parts[$k] }
foreach ($n in $images) { [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, (Join-Path $tmp $n), $n) }
$zip.Dispose()
Remove-Item $tmp -Recurse -Force

Write-Host "Da cai dat: $bundle"
Write-Host "Khoi dong lai AutoCAD -> tab 'Phan Lop' tren ribbon; LISP tu nap moi lan mo."
