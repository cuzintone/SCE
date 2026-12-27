unit SEFILES;

interface

uses Dos, Strings, SeUtil;

{$F+}
type
  TOpenProc = procedure(FName, Path: String);
{$F-}

procedure OpenDefaultConfigFiles(NoWin: Boolean; OpenProc: TOpenProc); far;

implementation

uses Tools;

procedure OpenDefaultConfigFiles(NoWin: Boolean; OpenProc: TOpenProc);
var
  BootRoot: PathStr;
  WinDir: PathStr;
  P: PathStr;
begin
  BootRoot := Chr(GetDOSBootDrive) + ':\';

  { Always open boot files from boot root }
  OpenProc('CONFIG.SYS', BootRoot);
  OpenProc('AUTOEXEC.BAT', BootRoot);
  OpenProc('FDCONFIG.SYS', BootRoot);
  OpenProc('FDAUTO.BAT', BootRoot);

  { 4DOS.INI: usually near COMSPEC }
  P := GetEnv('COMSPEC');
  if P <> '' then
    OpenProc('4DOS.INI', DirOfPath(P));

  if not NoWin then
  begin
    WinDir := FindWindowsDir(BootRoot);

    if WinDir <> '' then
    begin
      OpenProc('WIN.INI', WinDir);
      OpenProc('SYSTEM.INI', WinDir);

      { PROTOCOL.INI sometimes lives in Windows or Windows\SYSTEM }
      OpenProc('PROTOCOL.INI', WinDir + ';' + AddSlash(WinDir) + 'SYSTEM');
    end;

    { NTVDM case: try SYSTEMROOT for AUTOEXEC.NT / CONFIG.NT }
    P := GetEnv('SYSTEMROOT');
    if P <> '' then
    begin
      OpenProc('AUTOEXEC.NT', AddSlash(P) + 'SYSTEM32');
      OpenProc('CONFIG.NT',   AddSlash(P) + 'SYSTEM32');
    end;
  end;
end;

end.
