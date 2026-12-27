unit HeapView;

interface

uses Objects, Views, Drivers;

type
  PHeapView = ^THeapView;
  THeapView = object(TView)
    OldMem : LongInt;
    ShowHeap : Boolean;
    constructor Init(var Bounds: TRect);
    function IsHeapViewable : boolean;
    procedure Draw; virtual;
    procedure ToggleHeapView;
    procedure Update;
  end;

implementation


{------ Heap Window object ----------}

constructor THeapView.Init(var Bounds: TRect);
begin
  inherited Init(Bounds);
  OldMem := 0;
  ShowHeap := true;
end;

function THeapView.IsHeapviewable : boolean;
begin
  IsHeapViewable := (ShowHeap = True);
end;

procedure THeapView.ToggleHeapView;
begin
  ShowHeap := Not ShowHeap;
end;

procedure THeapView.Draw;
var
  S: String;
  B: TDrawBuffer;
  C: Byte;
begin
  OldMem := MemAvail;
  Str(OldMem, S);
  If (OldMem > 1024) and (OldMem < (1024 * 1024)) then
    begin
      OldMem := OldMem div 1024;
      Str(OldMem, S);
      S := S + ' K';
    end
  else
    begin
      OldMem := OldMem div (1024*1024);
      Str(OldMem, S);
      S := S + ' M';
    end;


  C := GetColor(2);
  MoveChar(B, ' ', C, Size.X);
  MoveStr(B, S, C);
  WriteLine(0, 0, Size.X, 1, B);
end;

procedure THeapView.Update;
begin
  if (OldMem <> MemAvail) then DrawView;
end;

end.