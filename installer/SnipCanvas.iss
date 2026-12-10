#ifndef ReleaseDir
  #define ReleaseDir "..\dist"
#endif
#define AppVersion GetVersionNumbersString(ReleaseDir + "\SnapFlow.exe")

[Setup]
AppId={{E6488497-589B-44F1-BBBC-F6A2E58193E8}
AppName=SnapFlow
AppVersion={#AppVersion}
AppVerName=SnapFlow {#AppVersion}
DefaultDirName={localappdata}\Programs\SnapFlow
DefaultGroupName=SnapFlow
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.19041
UninstallDisplayIcon={app}\SnapFlow.exe
SetupIconFile=..\assets\snipcanvas.ico
WizardStyle=modern
WizardImageFile=wizard-large.bmp,wizard-large-2x.bmp
WizardSmallImageFile=wizard-small.bmp,wizard-small-2x.bmp
DisableWelcomePage=no
Compression=lzma2
SolidCompression=yes
OutputDir={#ReleaseDir}
OutputBaseFilename=SnapFlow-Setup
; Makes Setup tell Windows to refresh its icon cache, so an updated icon shows on the taskbar and Start menu straight away.
ChangesAssociations=yes
CloseApplications=no
RestartApplications=no
UninstallDisplayName=SnapFlow
VersionInfoVersion={#AppVersion}

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Shortcuts:"; Flags: unchecked

[Files]
Source: "{#ReleaseDir}\SnapFlow.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\QUICKSTART.md"; DestDir: "{app}"; DestName: "README.md"; Flags: ignoreversion
Source: "{#ReleaseDir}\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#ReleaseDir}\THIRD-PARTY-NOTICES.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#ReleaseDir}\licenses\*.txt"; DestDir: "{app}\licenses"; Flags: ignoreversion

[Icons]
Name: "{group}\SnapFlow"; Filename: "{app}\SnapFlow.exe"; WorkingDir: "{app}"
Name: "{userdesktop}\SnapFlow"; Filename: "{app}\SnapFlow.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\SnapFlow.exe"; Description: "Open SnapFlow"; Flags: nowait postinstall skipifsilent unchecked

[Code]
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Command: String;
begin
  if CurUninstallStep = usUninstall then
    if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'SnapFlow', Command) then
      if CompareText(Command, '"' + ExpandConstant('{app}\SnapFlow.exe') + '" --tray') = 0 then
        RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'SnapFlow');
end;

procedure InitializeWizard();
begin
  WizardForm.WelcomeLabel2.Caption := 'Capture, annotate, and share screenshots with SnapFlow.' + #13#10 + #13#10 +
    'Before updating, choose Quit SnapFlow from the system tray so your current screenshot is saved.';
end;
