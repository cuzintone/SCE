unit SEDLGS;

interface

uses Objects, Views, Drivers, Dialogs, StdDlg, MsgBox, ColorSel, SeConst;

procedure ExecAboutDialog;
procedure ExecColorDialog;

implementation

uses App, Memory;

procedure ExecAboutDialog;
var
  S : String;
  R : TRect;
  D : PDialog;
begin
  R.Assign(0, 0, 55, 14);
  D := New(PDialog, Init(R, 'About System Config Editor'));
  with D^ do
  begin
    Options := Options or ofCentered;

    R.Assign(1, 3, 54, 4);
    S := #3 + ID;
    Insert(New(PStaticText, Init(R, S)));

    R.Assign(1, 5, 54, 6);
    FormatStr(S, #3 + sVersion, VERSION);
    Insert(New(PStaticText, Init(R, S)));

    R.Assign(1, 7, 54, 8);
    Insert(New(PStaticText, Init(R, #3 + Copyright)));

    R.Assign(1, 9, 54, 10);
    Insert(New(PStaticText, Init(R, #3 + 'GNU GPL 2.0')));

    R.Assign(23, 11, 32, 13);
    Insert(New(PButton, Init(R, '~C~lose', cmOK, bfDefault)));
  end;

  Application^.ExecuteDialog(D, nil);
end;

procedure ExecColorDialog;
var
  D : PDialog;
begin
  D := New(PColorDialog, Init('',
    ColorGroup('Desktop',          DesktopColorItems(nil),
    ColorGroup('Menus',            MenuColorItems(nil),
    ColorGroup('Editor/Windows',   WindowColorItems(wpBlueWindow, nil),
    ColorGroup('Dialog Boxes',     DialogColorItems(dpGrayDialog, nil),
      nil))))));

  D^.HelpCtx := hcColorDlg;

  if Application^.ExecuteDialog(D, Application^.GetPalette) <> cmCancel then
  begin
    DoneMemory;
    Application^.ReDraw;
  end;
end;

end.
