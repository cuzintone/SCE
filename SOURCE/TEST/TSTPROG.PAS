program ProgressBarDemo;

uses
  App, Views, Drivers, Menus, Dialogs, ProgressBar;

type
  TMyApp = object(TApplication)
    ProgressBar: PProgressBar;
    procedure InitStatusLine; virtual;
    procedure InitMenuBar; virtual;
    procedure Idle; virtual;
  end;

procedure TMyApp.InitStatusLine;
var
  R: TRect;
begin
  GetExtent(R);
  R.A.Y := R.B.Y - 1;
  StatusLine := New(PStatusLine, Init(R,
    NewStatusDef(0, $FFFF, nil, nil)));
end;

procedure TMyApp.InitMenuBar;
var
  R: TRect;
begin
  GetExtent(R);
  R.B.Y := R.A.Y + 1;
  MenuBar := New(PMenuBar, Init(R, NewMenu(
    NewSubMenu('~F~ile', hcNoContext, NewMenu(
      NewItem('~E~xit', 'Alt+X', kbAltX, cmQuit, hcNoContext, nil)), nil))));
end;

procedure TMyApp.Idle;
var
  Delay: LongInt;
begin
  inherited Idle;
  if ProgressBar^.Progress < 100 then
  begin
    Delay := MemAvail;  { Dummy activity for demonstration }
    ProgressBar^.SetProgress(ProgressBar^.Progress + 1);
    Delay := Delay div 10000;
    while Delay > 0 do Dec(Delay);  { Simulated delay }
  end;
end;

var
  R: TRect;
  App: TMyApp;

begin
  App.Init;

  R.Assign(10, 5, 50, 7);
  App.ProgressBar := New(PProgressBar, Init(R));
  App.Insert(App.ProgressBar);

  App.Run;
  App.Done;
end.
