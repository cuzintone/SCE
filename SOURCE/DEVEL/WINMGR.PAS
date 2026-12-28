program WindowManager;

uses
  App, Objects, Drivers, Views, Dialogs, StdDlg, Menus;

type
  PMyApp = ^TMyApp;
  TMyApp = object(TApplication)
    procedure InitMenuBar; virtual;
    procedure InitStatusLine; virtual;
    procedure HandleEvent(var Event: TEvent); virtual;
    procedure ShowWindowListDialog;
  end;

var
  MyApp: TMyApp;

procedure TMyApp.InitMenuBar;
var
  R: TRect;
begin
  GetExtent(R);
  R.B.Y := R.A.Y + 1;
  MenuBar := New(PMenuBar, Init(R,
    NewMenu(
      NewSubMenu('~W~indow', hcNoContext, NewMenu(
        NewItem('~L~ist Windows', '', kbNoKey, 100, hcNoContext,
        nil)),
      nil))
  ));
end;

procedure TMyApp.InitStatusLine;
var
  R: TRect;
begin
  GetExtent(R);
  R.A.Y := R.B.Y - 1;
  StatusLine := New(PStatusLine, Init(R,
    NewStatusDef(0, $FFFF,
      NewStatusKey('~F10~ Menu', kbF10, cmMenu,
      NewStatusKey('~Alt+X~ Exit', kbAltX, cmQuit, nil)), nil)));
end;

function WindowEnumerator(P: PView; var Args: pointer): Boolean;
begin
  if P^.Owner = DeskTop then
    PCollection(Args)^.Insert(NewStr(P^.GetTitle));
  WindowEnumerator := False;  // continue search
end;

procedure TMyApp.ShowWindowListDialog;
var
  R: TRect;
  D: PDialog;
  LB: PListBox;
  Strs: PStrCollection;
  WinList: PCollection;
  I: Integer;
  Selected: Integer;
  BtnOK, BtnCancel: PButton;
  TitleStr: PString;

  function GetWindowByTitle(const Title: String): PWindow;
  var
    P: PView;
  begin
    GetWindowByTitle := nil;
    P := DeskTop^.First;
    while P <> nil do
    begin
      if (P^.Owner = DeskTop) and (P^.GetTitle = Title) then
      begin
        GetWindowByTitle := PWindow(P);
        Exit;
      end;
      P := P^.Next;
    end;
  end;

begin
  Strs := New(PStrCollection, Init(10, 5));
  DeskTop^.FirstThat(@WindowEnumerator, pointer(Strs));

  if Strs^.Count = 0 then
  begin
    MessageBox('No open windows.', nil, mfInformation + mfOKButton);
    Dispose(Strs, Done);
    Exit;
  end;

  R.Assign(20, 5, 60, 18);
  D := New(PDialog, Init(R, 'Open Windows'));

  R.Assign(2, 2, 36, 9);
  LB := New(PListBox, Init(R, 1, nil));
  D^.Insert(LB);
  LB^.NewList(Strs); // take ownership

  R.Assign(8, 10, 18, 12);
  BtnOK := New(PButton, Init(R, 'Close', cmOK, bfDefault));
  D^.Insert(BtnOK);

  R.Assign(20, 10, 30, 12);
  BtnCancel := New(PButton, Init(R, 'Cancel', cmCancel, bfNormal));
  D^.Insert(BtnCancel);

  if ExecuteDialog(D, nil) = cmOK then
  begin
    Selected := LB^.Focused;
    if (Selected >= 0) and (Selected < Strs^.Count) then
    begin
      TitleStr := Strs^.At(Selected);
      GetWindowByTitle(TitleStr^)^.Close;
    end;
  end;

  Dispose(D, Done);
end;

procedure TMyApp.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
    case Event.Command of
      100: ShowWindowListDialog;
    else
      Exit;
    end;
  ClearEvent(Event);
end;

begin
  MyApp.Init;
  MyApp.Run;
  MyApp.Done;
end.
