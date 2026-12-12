; Logixa installer — installs a release payload over an existing install, or a fresh per-user install.
; Build inputs: /DMyAppVersion=<version> /DOutputName=<exe base name>

#ifndef MyAppVersion
  #define MyAppVersion "3.4.65"
#endif
#ifndef OutputName
  #define OutputName "logixa-setup-365"
#endif
#ifndef PayloadDir
  #define PayloadDir "payload"
#endif

[Setup]
AppId={{7C1B4F52-9A3E-4E7B-8B2D-5C6A9F0E3D11}
AppName=Logixa
AppVersion={#MyAppVersion}
AppVerName=Logixa {#MyAppVersion}
AppPublisher=Logixa
DefaultDirName={code:FindInstallDir}
UsePreviousAppDir=no
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableWelcomePage=yes
DisableReadyPage=yes
DisableFinishedPage=yes
DisableStartupPrompt=yes
PrivilegesRequired=lowest
OutputDir=Output
OutputBaseFilename={#OutputName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
AllowNoIcons=yes
UninstallDisplayIcon={app}\pharmacy_system.exe
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"

[Files]
Source: "{#PayloadDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autodesktop}\Logixa"; Filename: "{app}\pharmacy_system.exe"; WorkingDir: "{app}"

[Run]
Filename: "{app}\pharmacy_system.exe"; WorkingDir: "{app}"; Flags: nowait postinstall skipifsilent

[Code]
function SuspectDir(const Dir: string): Boolean;
var
  L: string;
begin
  L := Lowercase(Dir);
  Result := (Pos('\temp\', L) > 0) or (Pos('\temp', L) = Length(L) - 4) or
            (Pos('rartemp', L) > 0) or (Pos('rar$', L) > 0) or (Pos('\7z', L) > 0);
end;

function ExeIn(const Dir: string): Boolean;
begin
  Result := (Dir <> '') and FileExists(AddBackslash(Dir) + 'pharmacy_system.exe') and
            (not SuspectDir(Dir));
end;

function ShortcutTarget(const LnkPath: string): string;
var
  Shell, Lnk: Variant;
begin
  Result := '';
  try
    Shell := CreateOleObject('WScript.Shell');
    Lnk := Shell.CreateShortcut(LnkPath);
    Result := Lnk.TargetPath;
  except
    Result := '';
  end;
end;

function FindInstallDir(Param: string): string;
var
  Names: array[0..5] of string;
  I: Integer;
  Target: string;
  Desktop: string;
  FindRec: TFindRec;
begin
  Result := '';
  Names[0] := ExpandConstant('{sd}\pharmacy_system');
  Names[1] := 'C:\pharmacy_system';
  Names[2] := 'D:\pharmacy_system';
  Names[3] := 'E:\pharmacy_system';
  Names[4] := ExpandConstant('{localappdata}\Programs\Logixa');
  Names[5] := ExpandConstant('{userdocs}\pharmacy_system');
  for I := 0 to 5 do
    if (Result = '') and ExeIn(Names[I]) then
      Result := Names[I];
  if Result = '' then
  begin
    Desktop := ExpandConstant('{userdesktop}');
    if FindFirst(AddBackslash(Desktop) + '*.lnk', FindRec) then
    begin
      repeat
        Target := ShortcutTarget(AddBackslash(Desktop) + FindRec.Name);
        if (Result = '') and (CompareText(ExtractFileName(Target), 'pharmacy_system.exe') = 0) and
           (not SuspectDir(ExtractFileDir(Target))) then
          Result := ExtractFileDir(Target);
      until not FindNext(FindRec);
      FindClose(FindRec);
    end;
  end;
  if Result = '' then
    Result := ExpandConstant('{localappdata}\Programs\Logixa');
end;
