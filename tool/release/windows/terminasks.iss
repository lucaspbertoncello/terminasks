; The installer of Windows, made by Inno Setup 6 from the app that
; `flutter build windows --release` left in build/.
;
; Usage: iscc tool/release/windows/terminasks.iss
; The version and the name of the file come from the environment, where
; tool/ci/version.sh put them: in Git Bash, an argument that starts with a slash
; would become a path. The installer goes to dist/.

#define Version GetEnv("APP_VERSION")
#define FileName GetEnv("FILE_NAME")

#if Version == ""
  #error APP_VERSION: expected the version of the app, found nothing. Run tool/ci/version.sh before
#endif
#if FileName == ""
  #error FILE_NAME: expected how the name of the file starts, found nothing. Run tool/ci/version.sh before
#endif

; A build for tests is another program for Windows: it is installed beside the
; published one. An Id never changes: it is by it that a new version finds the
; one before. tool/smoke/app_names.ps1 and windows/runner/app_names.h repeat the
; other names.
#if Version == "0.0.0"
  #define Id "FCB8B20E-5AF5-41DF-8AAF-0EAC43453A57"
  #define Name "terminasks (teste)"
  #define Folder "terminasks-teste"
  #define Instance "Local\dev.terminasks.terminasks.teste"
#else
  #define Id "9907A951-B7E7-4ACE-BCB5-4816DBE5A604"
  #define Name "terminasks"
  #define Folder "terminasks"
  #define Instance "Local\dev.terminasks.terminasks"
#endif

[Setup]
AppId={{{#Id}}
AppName={#Name}
AppVersion={#Version}
UninstallDisplayName={#Name}
UninstallDisplayIcon={app}\terminasks.exe
; Only for this user, without an administrator.
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DefaultDirName={autopf}\{#Folder}
DisableDirPage=yes
DisableProgramGroupPage=yes
; Closes the open app to put the new version over it. An AppMutex would make the
; person close it by hand before that.
CloseApplications=yes
SourceDir=..\..\..
SetupIconFile=windows\runner\resources\app_icon.ico
OutputDir=dist
OutputBaseFilename={#FileName}-windows-x64-setup

[Languages]
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Files]
Source: "build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{autoprograms}\{#Name}"; Filename: "{app}\terminasks.exe"

[Run]
Filename: "{app}\terminasks.exe"; Description: "{cm:LaunchProgram,{#Name}}"; Flags: nowait postinstall skipifsilent

; There is no [UninstallDelete]: the data belongs to the person.

[Code]
// Asks to close the app, and gives up when the person cancels or when there is
// nobody to answer: nothing was deleted yet.
function InitializeUninstall(): Boolean;
begin
  Result := True;
  while Result and CheckForMutexes('{#Instance}') do
    Result := SuppressibleMsgBox('Feche o {#Name} e clique em OK para desinstalar.',
      mbError, MB_OKCANCEL, IDCANCEL) = IDOK;
end;
