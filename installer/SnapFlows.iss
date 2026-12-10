#ifndef ReleaseDir
  #define ReleaseDir "..\dist"
#endif
#define AppVersion GetVersionNumbersString(ReleaseDir + "\SnapFlows.exe")

[Setup]
AppId={{D2B7E901-6F4A-48C3-9A15-7C82E5B0A416}
AppName=SnapFlows
AppVersion={#AppVersion}
AppVerName=SnapFlows {#AppVersion}
DefaultDirName={localappdata}\Programs\SnapFlows
DefaultGroupName=SnapFlows
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.19041
UninstallDisplayIcon={app}\SnapFlows.exe
SetupIconFile=..\assets\snapflows.ico
WizardStyle=modern
WizardImageFile=wizard-large.bmp,wizard-large-2x.bmp
WizardSmallImageFile=wizard-small.bmp,wizard-small-2x.bmp
DisableWelcomePage=no
Compression=lzma2
SolidCompression=yes
OutputDir={#ReleaseDir}
OutputBaseFilename=SnapFlows-Setup
; Makes Setup tell Windows to refresh its icon cache, so an updated icon shows on the taskbar and Start menu straight away.
ChangesAssociations=yes
CloseApplications=no
RestartApplications=no
UninstallDisplayName=SnapFlows
VersionInfoVersion={#AppVersion}

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Shortcuts:"; Flags: unchecked

[Files]
Source: "{#ReleaseDir}\SnapFlows.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\QUICKSTART.md"; DestDir: "{app}"; DestName: "README.md"; Flags: ignoreversion
Source: "{#ReleaseDir}\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#ReleaseDir}\THIRD-PARTY-NOTICES.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#ReleaseDir}\licenses\*.txt"; DestDir: "{app}\licenses"; Flags: ignoreversion

[Icons]
Name: "{group}\SnapFlows"; Filename: "{app}\SnapFlows.exe"; WorkingDir: "{app}"
Name: "{userdesktop}\SnapFlows"; Filename: "{app}\SnapFlows.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\SnapFlows.exe"; Description: "Open SnapFlows"; Flags: nowait postinstall skipifsilent unchecked

[Code]
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Command: String;
begin
  if CurUninstallStep = usUninstall then
    if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'SnapFlows', Command) then
      if CompareText(Command, '"' + ExpandConstant('{app}\SnapFlows.exe') + '" --tray') = 0 then
        RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'SnapFlows');
end;

procedure InitializeWizard();
begin
  WizardForm.WelcomeLabel2.Caption := 'Capture, annotate, and share screenshots with SnapFlows.' + #13#10 + #13#10 +
    'Before updating, choose Quit SnapFlows from the system tray so your current screenshot is saved.';
end;
