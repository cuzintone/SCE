unit SEOPTS;

interface

uses Dos, Strings, Tools, GetOpt, SeConst;

type
  TSEOptions = record
    BW       : Boolean;
    Mono     : Boolean;
    NoWin    : Boolean;
    NoBackup : Boolean;
    WantUsage: Boolean;
    ProgName : String;
  end;

procedure InitSEOptions(var O: TSEOptions);
procedure ParseSEOptions(var O: TSEOptions);
procedure ShowUsageAndHalt(const ProgName: String);

implementation

uses Drivers, Memory, SEUtil;

{$F+}
type
  TOptHandler = procedure(var O: TSEOptions; const Value: String);
{$F-}

type
  TOptEntry = record
    Name       : String;
    Aliases    : String;   { comma-separated }
    NeedsValue : Boolean;
    Help       : String;
    Handler    : TOptHandler;
  end;

const
  OptCount = 5;

var
  OptTable : array[1..OptCount] of TOptEntry;

procedure HandleNoBackup(var O: TSEOptions; const Value: String); far;
begin
  O.NoBackup := True;
end;

procedure HandleBW(var O: TSEOptions; const Value: String); far;
begin
  O.BW := True;
end;

procedure HandleMono(var O: TSEOptions; const Value: String); far;
begin
  O.Mono := True;
end;

procedure HandleNoWin(var O: TSEOptions; const Value: String); far;
begin
  O.NoWin := True;
end;

procedure HandleHelp(var O: TSEOptions; const Value: String); far;
begin
  O.WantUsage := True;
end;

procedure InitOptTable;
begin
  OptTable[1].Name := 'B';
  OptTable[1].Aliases := 'B';
  OptTable[1].NeedsValue := False;
  OptTable[1].Help := 'turns off the auto-backup feature';
  OptTable[1].Handler := HandleNoBackup;

  OptTable[2].Name := 'BW';
  OptTable[2].Aliases := 'BW';
  OptTable[2].NeedsValue := False;
  OptTable[2].Help := 'show in black and white on a color monitor';
  OptTable[2].Handler := HandleBW;

  OptTable[3].Name := 'M';
  OptTable[3].Aliases := 'M';
  OptTable[3].NeedsValue := False;
  OptTable[3].Help := 'force monochrome mode';
  OptTable[3].Handler := HandleMono;

  OptTable[4].Name := 'NOWIN';
  OptTable[4].Aliases := 'NOWIN';
  OptTable[4].NeedsValue := False;
  OptTable[4].Help := 'don''t open Windows configuration files';
  OptTable[4].Handler := HandleNoWin;

  OptTable[5].Name := 'H';
  OptTable[5].Aliases := 'H,HELP';
  OptTable[5].NeedsValue := False;
  OptTable[5].Help := 'displays this help screen';
  OptTable[5].Handler := HandleHelp;
end;

function HasAlias(const Aliases, Opt: String): Boolean;
var
  I, StartPos : Integer;
  Token : String;
begin
  HasAlias := False;
  StartPos := 1;

  I := 1;
  while I <= Length(Aliases) do
  begin
    if Aliases[I] = ',' then
    begin
      Token := Copy(Aliases, StartPos, I - StartPos);
      if Token = Opt then begin HasAlias := True; Exit; end;
      StartPos := I + 1;
    end;
    Inc(I);
  end;

  Token := Copy(Aliases, StartPos, Length(Aliases) - StartPos + 1);
  if Token = Opt then HasAlias := True;
end;

function FindOptIndex(const Opt: String): Integer;
var
  I : Integer;
begin
  FindOptIndex := 0;
  for I := 1 to OptCount do
    if HasAlias(OptTable[I].Aliases, Opt) then
    begin
      FindOptIndex := I;
      Exit;
    end;
end;

procedure InitParserDefaults(Parser: PGetOpt);
begin
  Parser^.SetShortMode(smAuto);
  { Only true 1-letter options; do NOT include W so -BW stays "BW" }
  Parser^.SetOptString('HBM');
end;

function DispatchOption(var O: TSEOptions; const Opt, Value: String): Boolean;
var
  Idx : Integer;
begin
  DispatchOption := False;

  Idx := FindOptIndex(Opt);
  if Idx = 0 then Exit;

  DispatchOption := True;

  if OptTable[Idx].NeedsValue and (Value = '') then
  begin
    PrintStr('Error: missing value for option ' + Opt + #13#10);
    O.WantUsage := True;
    Exit;
  end;

  OptTable[Idx].Handler(O, Value);
end;

procedure PrintUsageLines(const ProgName: String);
var
  I : Integer;
  Nm : String;
  Pad : Integer;
begin
  PrintStr(ProgName + ' ');
  for I := 1 to OptCount do
  begin
    Nm := '-' + LowerCase(OptTable[I].Name);
    PrintStr('[' + Nm + '] ');
  end;
  PrintStr(#13#10#13#10);

  for I := 1 to OptCount do
  begin
    Nm := LowerCase(OptTable[I].Name);

    PrintStr(#9'-' + Nm);

    Pad := 6 - Length(Nm);
    while Pad > 0 do
    begin
      PrintStr(' ');
      Dec(Pad);
    end;

    PrintStr('- ' + OptTable[I].Help + #13#10);
  end;
end;

procedure InitSEOptions(var O: TSEOptions);
begin
  FillChar(O, SizeOf(O), 0);
  O.BW := False;
  O.Mono := False;
  O.NoWin := False;
  O.NoBackup := False;
  O.WantUsage := False;

  if ParamStr(0) <> '' then
    O.ProgName := GetProgName(ParamStr(0))
  else
    O.ProgName := 'SCE';
end;

procedure ParseSEOptions(var O: TSEOptions);
var
  Parser : PGetOpt;
  Option, Value : String;
  I : Integer;
begin
  InitOptTable;

  if ParamCount = 0 then Exit;

  Parser := New(PGetOpt, Init);
  InitParserDefaults(Parser);

  for I := 1 to ParamCount do
    Parser^.AddArg(ParamStr(I));

  while Parser^.NextOption(Option, Value) do
  begin
    Option := UpCaseStr(Option);

    if Parser^.ErrorMsg <> '' then
    begin
      PrintStr('Error: ' + Parser^.ErrorMsg + ' (' + Option + ')' + #13#10);
      Dispose(Parser, Done);
      Halt(1);
    end;

    if not DispatchOption(O, Option, Value) then
      PrintStr('Unknown option: ' + Option + #13#10);

    if O.WantUsage then
    begin
      Dispose(Parser, Done);
      ShowUsageAndHalt(O.ProgName);
    end;
  end;

  Dispose(Parser, Done);
end;

procedure ShowUsageAndHalt(const ProgName: String);
begin
  DoneSysError;
  DoneEvents;
  DoneVideo;
  DoneMemory;

  PrintStr(ID);
  PrintStr(#13#10#13#10'Editor for system configuration files'#13#10#13#10);
  PrintUsageLines(ProgName);
  Halt(0);
end;

end.
