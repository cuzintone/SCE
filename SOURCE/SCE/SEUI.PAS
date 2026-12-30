unit SEUI;

interface

uses Strings, App, Editors, StdDlg, Dialogs, MsgBox,
     Objects, Menus, Drivers, Views, HeapView
     {$IFNDEF NOLOG}, EventLog{$ENDIF};

type
  PSCApp = ^TSCApp;
  TSCApp = object(TApplication)
  {$IFNDEF NOLOG}
    Logger : PEventLog;
  {$ENDIF}
    ClipWindow : PEditWindow;
    BW, Mono, NoWin : Boolean;
    Heap : PHeapView;
    WinNum : Byte;

    procedure AdjustCommands;
    destructor Done; virtual;
    function GetWinNum : Byte;
    procedure HandleEvent(var Event : TEvent); virtual;
    procedure Idle; virtual;
    constructor Init;
    procedure InitMenuBar; virtual;
    procedure InitStatusLine; virtual;
    function IsBW : Boolean;
    function IsMono : Boolean;

    procedure Open(FName, Path : String);
    function OpenEditor(theFile: FNameStr; isClip, Visible: Boolean): PEditWindow;
    procedure OutOfMemory; virtual;

    procedure SetBW(_bw : Boolean);
    procedure SetMono(_mono : Boolean);
    procedure SetWinNum(awinnum : Byte);
  end;

implementation

uses Dos, Memory, SeConst, SEOPTS, SEHINTS, SEDLGS, SEFILES;

var
  OpenProcApp : PSCApp;

{$F+}
procedure GlobalOpenProc(FName, Path : String);
begin
  if OpenProcApp <> nil then
    OpenProcApp^.Open(FName, Path);
end;
{$F-}

{ -------- TSCApp helpers -------- }

procedure TSCApp.AdjustCommands;
begin
  SetCmdState([cmOpen, cmSave, cmSaveAs, cmCut, cmCopy, cmPaste, cmClear,
    cmUndo, cmPrint, cmClose, cmFind, cmReplace, cmSearchAgain], WinNum > 0);
end;

destructor TSCApp.Done;
begin
  {$IFNDEF NOLOG}
  if Logger <> nil then
    Logger^.LogEvent(elInfo,'Shutting down application');
  {$ENDIF}

  inherited Done;

  {$IFNDEF NOLOG}
  if Logger <> nil then
  begin
    Dispose(Logger, Done);
    Logger := nil;
  end;
  {$ENDIF}
end;

function TSCApp.GetWinNum : Byte;
begin
  GetWinNum := WinNum;
end;

procedure TSCApp.HandleEvent(var Event : TEvent);

  procedure ChangeDir;
  begin
    ExecuteDialog(New(PChDirDialog, Init(cdNormal, 0)), nil);
  end;

  procedure ChangeVideo;
  begin
    SetScreenMode(ScreenMode xor smFont8x8);
  end;

  procedure ShowClip;
  begin
    if ClipWindow <> nil then
    begin
      ClipWindow^.Select;
      ClipWindow^.Show;
    end;
  end;

  procedure ToggleHeap;
  begin
    if Heap^.IsHeapViewable then
      Heap^.Hide
    else
      Heap^.Show;
    Heap^.ToggleHeapView;
  end;

begin
  inherited HandleEvent(Event);

  if Event.What = evCommand then
  begin
    case Event.Command of
      cmOptionsVideo   : begin ChangeVideo; ClearEvent(Event); end;
      cmColors         : begin ExecColorDialog; ClearEvent(Event); end;
      cmClipShow       : begin ShowClip; ClearEvent(Event); end;
      cmChangeDir      : begin ChangeDir; ClearEvent(Event); end;
      cmAbout          : begin ExecAboutDialog; ClearEvent(Event); end;
      cmToggleHeapView : begin ToggleHeap; ClearEvent(Event); end;
    end;
  end;
end;

procedure TSCApp.Idle;
begin
  AdjustCommands;
  inherited Idle;
  if Heap <> nil then Heap^.Update;
end;

constructor TSCApp.Init;
var
  R : TRect;
  Opt : TSEOptions;
  CmdSet : TCommandSet;

  procedure OpenProc(const FName, Path: String); far;
  begin
    PSCApp(Application)^.Open(FName, Path);
  end;

begin
  CmdSet := [cmOpen, cmSave, cmSaveAs, cmCut, cmCopy, cmPaste, cmClear,
    cmUndo, cmPrint, cmFind, cmReplace, cmSearchAgain];

  MaxHeapSize := HeapSize;

  inherited Init;

  { parse command line }
  InitSEOptions(Opt);
  ParseSEOptions(Opt);

  BW := Opt.BW;
  Mono := Opt.Mono;
  NoWin := Opt.NoWin;

  {$IFNDEF NOLOG}
  Logger := New(PEventLog, Init('se.log', False));
  if Logger <> nil then Logger^.LogEvent(elInfo,'Application started');
  {$ENDIF}

  if Mono then
  begin
    SetScreenMode(smMono);
    {$IFNDEF NOLOG}
    if Logger <> nil then Logger^.LogEvent(elInfo,'Monochrome mode selected');
    {$ENDIF}
  end;

  if BW then
  begin
    SetScreenMode(smBW80);
    {$IFNDEF NOLOG}
    if Logger <> nil then Logger^.LogEvent(elInfo,'Black and white mode selected');
    {$ENDIF}
  end;

  { backup files default ON unless -B }
  if Opt.NoBackup then
    EditorFlags := EditorFlags and (not efBackupFiles)
  else
    EditorFlags := EditorFlags or efBackupFiles;

  GetExtent(R);
  Dec(R.B.X);
  R.A.X := R.B.X - 7; R.A.Y := R.B.Y - 1;
  Heap := New(PHeapView, Init(R));
  Insert(Heap);

  DisableCommands(CmdSet);
  EditorDialog := StdEditorDialog;

  ClipWindow := OpenEditor('', True, False);
  if ClipWindow <> nil then
  begin
    Clipboard := ClipWindow^.Editor;
    Clipboard^.CanUndo := False;
  end;

  WinNum := 1;

  {$IFNDEF NOLOG}
  if Logger <> nil then Logger^.LogEvent(elInfo,'Opening configuration files');
  {$ENDIF}
  OpenProcApp := PSCApp(Application);
  OpenDefaultConfigFiles(NoWin, GlobalOpenProc);

  Cascade;
end;

procedure TSCApp.InitMenuBar;
var R : TRect;
begin
  GetExtent(R);
  R.B.Y := R.A.Y + 1;
  MenuBar := New(PMenuBar, Init(R, NewMenu(
    NewSubMenu('~'#240'~', hcNoContext, NewMenu(
      NewItem('~A~bout...', '', kbNoKey, cmAbout, hcAbout, nil)),
    NewSubMenu('~F~ile', hcFileMenu, NewMenu(
      StdFileMenuItems(nil)
      ),
    NewSubMenu('~E~dit', hcEditMenu, NewMenu(
      StdEditMenuItems(
      NewLine(
      NewItem('~S~how clipboard', '', kbNoKey, cmClipShow, hcClipShow,
        nil)))),
    NewSubMenu('~S~earch', hcSearchMenu, NewMenu(
      NewItem('~F~ind...', '', kbNoKey, cmFind, hcFind,
      NewItem('~R~eplace...', '', kbNoKey, cmReplace, hcReplace,
      NewItem('~S~earch again', '', kbNoKey, cmSearchAgain, hcSearchAgain,
      nil)))),
    NewSubMenu('~O~ptions', hcOptionsMenu, NewMenu(
      NewItem('~T~oggle video', '', kbNoKey, cmOptionsVideo, hcOptionsVideo,
      NewItem('Toggle ~H~eap View', '', kbNoKey, cmToggleHeapView, hcNoContext,
      NewItem('~C~olors...', '', kbNoKey, cmColors, hcColors,
    nil)))),
    NewSubMenu('~W~indow', hcWindowMenu, NewMenu(
      StdWindowMenuItems(nil)),
    nil)))))))));

end;

procedure TSCApp.InitStatusLine;
var R : TRect;
begin
  GetExtent(R);
  R.A.Y := R.B.Y - 1;
  StatusLine := New(PHintStatusLine, Init(R,
    NewStatusDef(0, 999,
      NewStatusKey('~F1~ Help', kbF1, cmHelp,
      NewStatusKey('~F2~ Save', kbF2, cmSave,
      NewStatusKey('~Alt+F3~ Close', kbAltF3, cmClose,
      StdStatusKeys(nil)))),
    NewStatusDef(1000, $FFFF,
      NewStatusKey('~F1~ Help', kbF1, cmHelp,
      nil), nil))));
end;

function TSCApp.IsBW : Boolean;
begin
  IsBW := (BW = True);
end;

function TSCApp.IsMono : Boolean;
begin
  IsMono := (Mono = True);
end;

procedure TSCApp.Open(FName, Path : String);
var
  P : PathStr;
begin
  P := FSearch(FName, Path);
  if Length(P) <> 0 then OpenEditor(FExpand(P), False, True);
end;


function TSCApp.OpenEditor(theFile: FNameStr;
  isClip, Visible: Boolean): PEditWindow;
var
  P: PEditWindow;
  R: TRect;
begin
  OpenEditor := nil;

  DeskTop^.GetExtent(R);

  if isClip then
    P := New(PEditWindow, Init(R, '', wnNoNumber))
  else
    P := New(PEditWindow, Init(R, theFile, WinNum));

  if P = nil then
  begin
    OutOfMemory;
    Exit;
  end;

  if not Visible then P^.Hide;

  P := PEditWindow(InsertWindow(P));

  if P <> nil then
  begin
    if not isClip then Inc(WinNum);
    OpenEditor := P;
  end;
end;


procedure TSCApp.OutOfMemory;
begin
  MessageBox('Not enough memory for this operation.', nil, mfError + mfOkButton);
  {$IFNDEF NOLOG}
  if Logger <> nil then Logger^.LogEvent(elError,'Out of Memory');
  {$ENDIF}
end;

procedure TSCApp.SetBW(_bw : Boolean);
begin
  BW := _bw;
end;

procedure TSCApp.SetMono(_mono : Boolean);
begin
  Mono := _mono;
end;

procedure TSCApp.SetWinNum(awinnum : Byte);
begin
  WinNum := awinnum;
end;

{$IFDEF Debug}
begin
  WriteLn('Loading user interface module...');
{$ENDIF}
end.
