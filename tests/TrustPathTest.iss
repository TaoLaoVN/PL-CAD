; Kiem thu TrustPath.isi tren khoa registry tam, khong cai gi. Chay qua tests\Trust-Tests.ps1
[Setup]
AppName=PhanLopTrustTest
AppVersion=1
DefaultDirName={tmp}
PrivilegesRequired=lowest
Uninstallable=no
OutputBaseFilename=TrustPathTest

[Code]
#include "..\TrustPath.isi"
const T = 'Software\PhanLopTrustTest';
var Log1: String;
procedure Eq(Name, Want, Got: String);
begin
  if Want = Got then Log1 := Log1 + 'ok ' + Name + #13#10
  else Log1 := Log1 + 'FAIL ' + Name + ': [' + Got + ']' + #13#10;
end;
function V(K: String): String;
begin
  Result := '(khong co)';
  RegQueryStringValue(HKCU, T + K, 'TRUSTEDPATHS', Result);
end;
function InitializeSetup(): Boolean;
var A, B, C: String;
begin
  Eq('trong', 'C:\P', TrustEdit('', 'C:\P', True));
  Eq('giu muc cu', 'X;Y\...;C:\P', TrustEdit('X;Y\...', 'C:\P', True));
  Eq('da co', 'X;c:/p/;Y', TrustEdit('X;c:/p/;Y', 'C:\P', True));
  Eq('dang UserProfile', '%UserProfile%\Q', TrustEdit('%UserProfile%\Q', GetEnv('USERPROFILE') + '\Q', True));
  Eq('go', 'X;Y', TrustEdit('X;C:\P;Y', 'C:\P', False));
  Eq('go khi khong co', 'X', TrustEdit('X', 'C:\P', False));
  RegDeleteKeyIncludingSubkeys(HKCU, T);
  A := '\R26.0\ACAD-1:409\Profiles\<<P 1>>\Variables'; B := '\R25.0\ACAD-2:409\Profiles\P2\Variables'; C := '\R25.0\ACAD-2:409\Profiles\P3';
  RegWriteStringValue(HKCU, T + A, 'TRUSTEDPATHS', 'X');
  RegWriteStringValue(HKCU, T + B, 'SECURELOAD', '1');
  RegWriteStringValue(HKCU, T + C, 'x', '1');
  TrustAll(T, 'C:\P', True);
  Eq('registry them', 'X;C:\P', V(A));
  Eq('registry chua co gia tri', 'C:\P', V(B));
  Eq('registry khong co Variables', '(khong co)', V(C + '\Variables'));
  TrustAll(T, 'C:\P', False);
  Eq('registry go', 'X', V(A));
  RegDeleteKeyIncludingSubkeys(HKCU, T);
  SaveStringToFile(ExpandConstant('{param:out}'), Log1 + 'XONG', False);
  Result := False;
end;
