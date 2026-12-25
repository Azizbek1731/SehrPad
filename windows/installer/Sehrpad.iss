; Built by CI:  iscc /DArch=x64 /DPadVer=0.1.0 installer\Sehrpad.iss
#ifndef Arch
  #define Arch "x64"
#endif
#ifndef PadVer
  #define PadVer "0.0.0"
#endif
[Setup]
AppId={{2D1C0B47-93A5-4E0E-8F6A-5B7E1D94C3A2}
AppName=Sehrpad
AppVersion={#PadVer}
AppPublisher=Sehrpad
VersionInfoVersion={#PadVer}
DefaultDirName={localappdata}\Programs\Sehrpad
DisableProgramGroupPage=yes
DisableDirPage=yes
PrivilegesRequired=lowest
#if Arch == "arm64"
ArchitecturesAllowed=arm64
ArchitecturesInstallIn64BitMode=arm64
OutputBaseFilename=Sehrpad-Setup-arm64
#else
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputBaseFilename=Sehrpad-Setup
#endif
MinVersion=10.0.19041
OutputDir=..\out
SetupIconFile=..\src\Sehrpad\Assets\Sehrpad.ico
UninstallDisplayIcon={app}\Sehrpad.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=no

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"

[Files]
Source: "..\out\{#Arch}\Sehrpad.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\Sehrpad"; Filename: "{app}\Sehrpad.exe"

[Run]
Filename: "{app}\Sehrpad.exe"; Description: "{cm:LaunchProgram,Sehrpad}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{app}\Sehrpad.exe"; Parameters: "--quit"; Flags: runhidden; RunOnceId: "quit"

[UninstallDelete]
Type: files; Name: "{app}\Sehrpad-update.exe"
Type: files; Name: "{app}\Sehrpad.exe.new"

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueName: "Sehrpad"; ValueType: none; Flags: uninsdeletevalue

[Code]
procedure Quit();
var Code: Integer;
begin
  if FileExists(ExpandConstant('{app}\Sehrpad.exe')) then
  begin
    Exec(ExpandConstant('{app}\Sehrpad.exe'), '--quit', '', SW_HIDE, ewWaitUntilTerminated, Code);
    Sleep(1500);
  end;
end;
function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Quit(); Result := '';
end;
procedure CurUninstallStepChanged(Step: TUninstallStep);
begin
  if Step = usUninstall then Sleep(1500);
end;
