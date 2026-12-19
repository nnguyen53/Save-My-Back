[Setup]
AppId=HelpMyBack
AppName=Help My Back
AppVersion=1.0.0
DefaultDirName={localappdata}\Programs\Help My Back
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=dist
OutputBaseFilename=Help-My-Back-Setup
SetupIconFile=icon.ico
UninstallDisplayIcon={app}\HelpMyBack.exe
Compression=lzma2/fast
SolidCompression=yes
WizardStyle=modern
[Files]
Source: "portable\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs
[Icons]
Name: "{autoprograms}\Help My Back"; Filename: "{app}\HelpMyBack.exe"
Name: "{autodesktop}\Help My Back"; Filename: "{app}\HelpMyBack.exe"
[UninstallDelete]
Type: files; Name: "{app}\qt.conf"
[Code]
procedure CurUninstallStepChanged(Step: TUninstallStep);
var V: String;
begin
 if (Step = usUninstall) and RegQueryStringValue(HKCU,'Software\Microsoft\Windows\CurrentVersion\Run','HelpMyBack',V) and (V = ExpandConstant('"{app}\HelpMyBack.exe" --tray')) then
  RegDeleteValue(HKCU,'Software\Microsoft\Windows\CurrentVersion\Run','HelpMyBack');
end;
