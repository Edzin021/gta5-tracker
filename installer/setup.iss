[Setup]
AppName=GTA V Enhanced Platinum Tracker
AppVersion=1.0.0
DefaultDirName={autopf}\GTA5E Tracker
DefaultGroupName=GTA5E Tracker
OutputDir=..\dist
OutputBaseFilename=GTA5E_Tracker_Setup
Compression=lzma
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64compatible

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\GTA5E Tracker"; Filename: "{app}\gta5e_tracker.exe"
Name: "{autodesktop}\GTA5E Tracker"; Filename: "{app}\gta5e_tracker.exe"

[Run]
Filename: "{app}\gta5e_tracker.exe"; Description: "Abrir o aplicativo"; Flags: postinstall nowait skipifsilent
