#ifndef SourceDir
  #error "SourceDir must be passed via /DSourceDir=<path>"
#endif
#ifndef AppVersion
  #define AppVersion "1.151.0.6"
#endif

[Setup]
AppId={{CC6B787D-37A0-49E8-AE24-8559A032BE0C}
AppName=RSCode
AppVersion={#AppVersion}
AppVerName=RSCode {#AppVersion}
AppPublisher=ismailabs (derived from rokartur/rscode)
AppPublisherURL=https://github.com/ismailabs/rscode
AppSupportURL=https://github.com/ismailabs/rscode
AppUpdatesURL=https://github.com/ismailabs/rscode/releases
DefaultDirName={localappdata}\Programs\RSCode
DefaultGroupName=RSCode
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename=rscode
SetupIconFile=..\assets\vscode-orange.ico
UninstallDisplayIcon={app}\rscode.exe
UninstallDisplayName=RSCode
Compression=lzma2/normal
SolidCompression=yes
WizardStyle=modern
ChangesEnvironment=yes
CloseApplications=yes
LicenseFile=..\LICENSE.txt

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"
Name: "addtopath"; Description: "Add RSCode CLI (bin) to user PATH"; GroupDescription: "Other:"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Excludes: "unins000.exe,unins000.dat,*.bak,create-shortcuts.ps1"

[Icons]
Name: "{group}\RSCode"; Filename: "{app}\rscode.exe"; IconFilename: "{app}\rscode.exe"
Name: "{autodesktop}\RSCode"; Filename: "{app}\rscode.exe"; IconFilename: "{app}\rscode.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\rscode.exe"; Description: "{cm:LaunchProgram,RSCode}"; Flags: nowait postinstall skipifsilent

[Code]
const
  EnvSubkey = 'Environment';

procedure AddToUserPath(const BinDir: string);
var
  Paths, LowerPaths, LowerBin: string;
begin
  if not RegQueryStringValue(HKEY_CURRENT_USER, EnvSubkey, 'Path', Paths) then
    Paths := '';

  LowerPaths := ';' + LowerCase(Paths) + ';';
  LowerBin := ';' + LowerCase(BinDir) + ';';
  if Pos(LowerBin, LowerPaths) > 0 then
    Exit;

  if (Paths <> '') and (Paths[Length(Paths)] <> ';') then
    Paths := Paths + ';';
  Paths := Paths + BinDir;
  RegWriteExpandStringValue(HKEY_CURRENT_USER, EnvSubkey, 'Path', Paths);
end;

procedure RemoveFromUserPath(const BinDir: string);
var
  Paths, LowerPaths, LowerBin, NewPaths: string;
  P: Integer;
begin
  if not RegQueryStringValue(HKEY_CURRENT_USER, EnvSubkey, 'Path', Paths) then
    Exit;

  LowerPaths := ';' + LowerCase(Paths) + ';';
  LowerBin := ';' + LowerCase(BinDir) + ';';
  P := Pos(LowerBin, LowerPaths);
  if P = 0 then
    Exit;

  NewPaths := Copy(';' + Paths + ';', 1, P - 1) + ';' +
              Copy(';' + Paths + ';', P + Length(LowerBin), MaxInt);
  while Pos(';;', NewPaths) > 0 do
    StringChangeEx(NewPaths, ';;', ';', True);
  if (NewPaths <> '') and (NewPaths[1] = ';') then
    Delete(NewPaths, 1, 1);
  if (NewPaths <> '') and (NewPaths[Length(NewPaths)] = ';') then
    Delete(NewPaths, Length(NewPaths), 1);

  RegWriteExpandStringValue(HKEY_CURRENT_USER, EnvSubkey, 'Path', NewPaths);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and WizardIsTaskSelected('addtopath') then
    AddToUserPath(ExpandConstant('{app}\bin'));
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
    RemoveFromUserPath(ExpandConstant('{app}\bin'));
end;
