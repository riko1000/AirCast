#define AppVersion "0.9"

[Setup]
AppId={{51C1DF9A-3420-45C7-A55C-665EEB9C1C63}
AppName=AirCast
AppVersion={#AppVersion}
AppVerName=AirCast {#AppVersion}
AppPublisher=AirCast
DefaultDirName={localappdata}\Programs\AirCast
DisableDirPage=no
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64os
OutputDir=dist
OutputBaseFilename=AirCastSetup
SetupIconFile=AirCast.ico
UninstallDisplayIcon={app}\AirCast.ico
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern

[Files]
Source: "AirCast.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "AirCast.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "engine\*"; DestDir: "{app}\engine"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "driver\*"; DestDir: "{app}\driver"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "build\python-3.12.10-amd64.exe"; Flags: dontcopy

[Icons]
Name: "{autoprograms}\AirCast"; Filename: "{app}\AirCast.exe"; IconFilename: "{app}\AirCast.ico"; WorkingDir: "{app}"
Name: "{autodesktop}\AirCast"; Filename: "{app}\AirCast.exe"; IconFilename: "{app}\AirCast.ico"; WorkingDir: "{app}"

[Code]
function PythonRegisteredAt(const RootKey: Integer; const BaseKey: String): Boolean;
var
  Versions: TArrayOfString;
  I: Integer;
  InstallDir: String;
  InstallKey: String;
begin
  Result := False;
  if not RegGetSubkeyNames(RootKey, BaseKey, Versions) then
    Exit;

  for I := 0 to GetArrayLength(Versions) - 1 do
  begin
    InstallKey := BaseKey + '\' + Versions[I] + '\InstallPath';
    if RegQueryStringValue(RootKey, InstallKey, '', InstallDir) and
       FileExists(AddBackslash(InstallDir) + 'python.exe') then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

function IsPythonInstalled: Boolean;
begin
  Result :=
    PythonRegisteredAt(HKCU, 'Software\Python\PythonCore') or
    PythonRegisteredAt(HKLM, 'Software\Python\PythonCore') or
    PythonRegisteredAt(HKLM, 'Software\WOW6432Node\Python\PythonCore');
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
  PythonInstaller: String;
begin
  Result := '';
  if IsPythonInstalled then
    Exit;

  ExtractTemporaryFile('python-3.12.10-amd64.exe');
  PythonInstaller := ExpandConstant('{tmp}\python-3.12.10-amd64.exe');
  if not Exec(
    PythonInstaller,
    '/quiet InstallAllUsers=0 PrependPath=0 Include_launcher=0 Include_test=0 Shortcuts=0',
    '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
  begin
    Result := 'Python is required, but its installer could not be started.';
    Exit;
  end;

  if (ResultCode <> 0) and (ResultCode <> 3010) then
  begin
    Result := Format('Python installation failed with exit code %d.', [ResultCode]);
    Exit;
  end;

  if ResultCode = 3010 then
    NeedsRestart := True;

  if not IsPythonInstalled then
    Result := 'Python setup finished, but no registered Python installation was found.';
end;
