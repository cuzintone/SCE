{


        System Configuration Editor
        Version 1.0
        Written by Antony Gordon
        Copyright AGE Software

        ----------------------------------

        Filename:BUILDNUM.PAS
        Build number generator class
}

unit BuildNum;

interface

uses
  Dos, Objects;

type
  PBuildNumber = ^TBuildNumber;
  TBuildNumber = object(TObject)
  private
    FBuildNum: LongInt;
    FYear, FMonth, FDay, FHour, FMin: Word;
    procedure Update;
  public
    constructor Init;
    function Current: LongInt;
    function Increment: LongInt;
    procedure Store(var S: TStream); virtual;
    constructor Load(var S: TStream);
    procedure WriteInclude(const FileName: string);
  end;

const
  RBuildNumber: TStreamRec = (
    ObjType: 1001;
    VmtLink: Ofs(TypeOf(TBuildNumber)^);
    Load: @TBuildNumber.Load;
    Store: @TBuildNumber.Store
  );

procedure RegisterBuildNumber;

implementation

{------------------------------------------------------------}
function LeadingZero(N: Word): String;
var
  S: String;
begin
  Str(N, S);
  if N < 10 then
    S := '0' + S;
  LeadingZero := S;
end;

constructor TBuildNumber.Init;
begin
  FBuildNum := 0;
end;

procedure TBuildNumber.Update;
var
  Dow, Sec, Sec100: Word;
  Interval: Integer;
begin
  GetDate(FYear, FMonth, FDay, Dow);
  GetTime(FHour, FMin, Sec, Sec100);
  Interval := (FHour * 60 + FMin) div 2;

  FBuildNum := (FYear mod 100) * 10000000 +
               (FMonth * 100000) +
               (FDay * 1000) +
               Interval;
end;

function TBuildNumber.Current: LongInt;
begin
  Current := FBuildNum;
end;

function TBuildNumber.Increment: LongInt;
begin
  Update;
  Increment := FBuildNum;
end;

procedure TBuildNumber.Store(var S: TStream);
begin
  S.Write(FBuildNum, SizeOf(FBuildNum));
  S.Write(FYear, SizeOf(FYear));
  S.Write(FMonth, SizeOf(FMonth));
  S.Write(FDay, SizeOf(FDay));
  S.Write(FHour, SizeOf(FHour));
  S.Write(FMin, SizeOf(FMin));
end;

constructor TBuildNumber.Load(var S: TStream);
begin
  inherited Init;
  S.Read(FBuildNum, SizeOf(FBuildNum));
  S.Read(FYear, SizeOf(FYear));
  S.Read(FMonth, SizeOf(FMonth));
  S.Read(FDay, SizeOf(FDay));
  S.Read(FHour, SizeOf(FHour));
  S.Read(FMin, SizeOf(FMin));
end;

procedure TBuildNumber.WriteInclude(
  const FileName: string);
var
  F: Text;
begin
  Assign(F, FileName);
  Rewrite(F);

  Writeln(F,
    '{ version.inc - auto-generated, do not edit manually }');

  Writeln(F, 'const');
  Writeln(F, '  BuildNumber = ', FBuildNum, ';');

  Writeln(F, '  BuildDate   = ''',
    FYear:4, '-',
    LeadingZero(FMonth), '-',
    LeadingZero(FDay), ''';');

  Writeln(F, '  BuildTime   = ''',
    LeadingZero(FHour), ':',
    LeadingZero(FMin), ''';');

  Close(F);
end;

procedure RegisterBuildNumber;
begin
  RegisterType(RBuildNumber);
end;

end.
