; PhanLop - gói cài đặt AutoCAD plugin (per-user, không cần quyền admin)
#define AppVer "2.8.4"

[Setup]
AppId={{5B9E2C34-8A71-4D0F-B6C3-2E7A91D4F508}
AppName=PhanLop - Phân lớp đất đắp
AppVersion={#AppVer}
AppPublisher=PhanLop
DefaultDirName={userappdata}\Autodesk\ApplicationPlugins\PhanLop.bundle
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=release
OutputBaseFilename=PhanLop-Setup-{#AppVer}
Compression=lzma2
SolidCompression=yes
UninstallDisplayName=PhanLop - Phân lớp đất đắp {#AppVer}
WizardStyle=modern

[Tasks]
Name: trust; Description: "Tin cậy thư mục cài PhanLop, để AutoCAD không hỏi nạp LISP mỗi lần mở bản vẽ (mọi file LISP trong thư mục này sẽ được nạp mà không hỏi)"; Flags: unchecked

[Files]
Source: "dist\PhanLop.bundle\PackageContents.xml"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\PhanLop.bundle\Contents\*"; DestDir: "{app}\Contents"; Flags: ignoreversion recursesubdirs

[Messages]
FinishedLabel=Đã cài đặt PhanLop.%n%nKhởi động lại AutoCAD (đóng hẳn rồi mở lại) để thấy tab "Phân Lớp" trên Ribbon. LISP tự nạp mỗi lần mở AutoCAD.

[Code]
#include "TrustPath.isi"

// Cai im lang (PLUPDATE) thi khong dong vao thiet lap tin cay; PhanLop.lsp tu hoi 1 lan
procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and (not WizardSilent) and WizardIsTaskSelected('trust') then
    TrustAll('Software\Autodesk\AutoCAD', ExpandConstant('{app}\Contents'), True);
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usPostUninstall then
    TrustAll('Software\Autodesk\AutoCAD', ExpandConstant('{app}\Contents'), False);
end;
