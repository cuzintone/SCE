unit ProgressBar;

interface

uses
  Objects, Views;

type
  PProgressBar = ^TProgressBar;
  TProgressBar = object(TView)
    Progress: Integer;  { 0 to 100 }

    constructor Init(var Bounds: TRect);
    procedure Draw; virtual;
    procedure SetProgress(Value: Integer);
  end;

implementation

{ TProgressBar }


function IntToStr(I: Longint): String;
{ Convert any integer type to a string }
var
 S: string[11];
begin
 Str(I, S);
 IntToStr := S;
end;



constructor TProgressBar.Init(var Bounds: TRect);
begin
  inherited Init(Bounds);
  Options := Options or ofFramed;
  Progress := 0;
end;

procedure TProgressBar.SetProgress(Value: Integer);
begin
  if Value < 0 then Value := 0;
  if Value > 100 then Value := 100;
  if Progress <> Value then
  begin
    Progress := Value;
    DrawView;
  end;
end;

procedure TProgressBar.Draw;
var
  BarWidth, Filled: Integer;
  I: Integer;
  ProgressStr: string;
begin
  BarWidth := Size.X - 2; { Exclude frame borders }
  Filled := (BarWidth * Progress) div 100;

  WriteChar(0, 0, #176, Size.X);  { Clear with light shade }

  for I := 0 to Filled - 1 do
    WriteChar(I + 1, 0, #219, 1); { Solid block }

  { Display percentage in the center }
  ProgressStr := IntToStr(Progress) + '%';
  I := (BarWidth div 2) - (Length(ProgressStr) div 2);
  WriteStr(I + 1, 0, ProgressStr);
end;

end.
