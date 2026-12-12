#define AppName "BLOCKVERSE"
#define AppVersion "0.1.0"

[Setup]
AppId={{BA9CCBE3-9C20-4D7B-8EB4-5F7B31209234}
AppName={#AppName}
AppVersion={#AppVersion}
DefaultDirName={autopf}\BLOCKVERSE
DefaultGroupName=BLOCKVERSE
OutputDir=..\Build\Installer
OutputBaseFilename=BLOCKVERSE-Setup
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=admin
UninstallDisplayIcon={app}\BLOCKVERSE Launcher.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Files]
Source: "..\Build\Launcher\BLOCKVERSE Launcher.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\Build\Game\*"; DestDir: "{app}\Game"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\BLOCKVERSE"; Filename: "{app}\BLOCKVERSE Launcher.exe"
Name: "{autodesktop}\BLOCKVERSE"; Filename: "{app}\BLOCKVERSE Launcher.exe"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"

[Run]
Filename: "{app}\BLOCKVERSE Launcher.exe"; Description: "Launch BLOCKVERSE"; Flags: postinstall nowait skipifsilent
