uses
  Objects, Drivers, Views, App, Dialogs, Menus;

const
  cmSwitch = 1001;

procedure ShowWindowList;
var
  D       : PDialog;
  R       : TRect;
  LB      : PListBox;
  SB      : PScrollBar;
  Titles  : PCollection;   { collection of PString for the listbox }
  Wins    : PCollection;   { parallel collection of PWindow pointers }
  P       : PView;
  ps      : PString;
  W       : PWindow;
  Code    : Word;
  i       : Integer;
begin
  { Create collections }
  New(Titles, Init(10, 10));
  New(Wins,   Init(10, 10));

  { Populate collections: Titles holds PString copies, Wins holds PWindow pointers }
  P := DeskTop^.First;
  while P <> nil do
  begin
    if PWindow(P) <> nil then
    begin
      New(ps);
      ps := PWindow(P)^.Title;  { copy title into a heap string }
      Titles^.Insert(ps);

      Wins^.Insert(PWindow(P));  { store pointer to window }
    end;
    P := P^.Next;
  end;

  { Build dialog }
  R.Assign(10, 5, 50, 18);
  New(D, Init(R, 'Open Windows'));
  D^.Options := D^.Options or ofCentered;

  { Add a scrollbar for the listbox }
  R.Assign(34, 2, 35, 12);
  New(SB, Init(R));

  { Create listbox: 1 column, with scrollbar }
  R.Assign(2, 2, 34, 12);
  New(LB, Init(R, 1, SB));
  LB^.NewList(Titles);   { attach the collection }
  D^.Insert(LB);
  D^.Insert(SB);

  { Buttons }
  R.Assign(36, 2, 48, 4);
  D^.Insert(New(PButton, Init(R, '~S~witch', cmSwitch, bfNormal)));
  R.Assign(36, 5, 48, 7);
  D^.Insert(New(PButton, Init(R, '~C~lose', cmOK, bfDefault)));
  R.Assign(36, 8, 48, 10);
  D^.Insert(New(PButton, Init(R, 'Cancel', cmCancel, bfNormal)));

  { Execute }
  Code := Desktop^.ExecView(D);

  { If user selected an item, map it back to the window }
  if (LB^.Focused <> -1) and (LB^.Focused < Wins^.Count) then
  begin
    W := PWindow(Wins^.At(LB^.Focused));
    if W <> nil then
    begin
      case Code of
        cmSwitch: W^.Select;  { focus the window }
        cmOK:     W^.Close;            { close the window }
      end;
    end;
  end;

  Dispose(D, Done);

  { Clean up: dispose PStrings in Titles }
  for i := Titles^.Count - 1 downto 0 do
  begin
    ps := PString(Titles^.At(i));
    Dispose(ps);
  end;
  Dispose(Titles, Done);
  Dispose(Wins, Done);
end;

begin
end.