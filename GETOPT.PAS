{$X+}
unit GetOpt;

interface

uses Objects;

type
  TShortMode = (smWord, smGroup, smAuto);

  PLongOpt = ^TLongOpt;
  TLongOpt = record
    Name   : PString;
    HasArg : Boolean;
  end;

  PGetOpt = ^TGetOpt;
  TGetOpt = object
    Args         : PStringCollection;
    NonOptions   : PStringCollection;
    LongOpts     : PCollection;

    CurrentIndex : Integer;
    EndOfOptions : Boolean;

    ShortMode    : TShortMode;
    ShortPos     : Integer;   { for grouped short options }
    OptString    : String;    { e.g. 'bwmh' or 'ab:c' }

    ErrorMsg     : String;
    ErrorOpt     : String;
    ErrorIndex   : Integer;

    constructor Init;
    destructor Done; virtual;

    procedure Clear;
    procedure AddArg(const S: String);

    procedure SetShortMode(Mode: TShortMode);
    procedure SetOptString(const S: String);

    procedure AddLongOption(const Name: String; HasArg: Boolean);

    function NextOption(var Opt, Value: String): Boolean;

  private
    function IsOptionLike(const S: String): Boolean;
    function FindLongOpt(const Name: String; var HasArg: Boolean): Boolean;
    function ShortKnown(C: Char): Boolean;
    function ShortNeedsArg(C: Char): Boolean;
    function ShouldGroupToken(const S: String): Boolean;
    procedure SetError(const Msg, Opt: String);
  end;

implementation

constructor TGetOpt.Init;
begin
  Args := New(PStringCollection, Init(10, 10));
  NonOptions := New(PStringCollection, Init(10, 10));
  LongOpts := New(PCollection, Init(10, 10));

  CurrentIndex := 0;
  EndOfOptions := False;

  ShortMode := smWord;  { default keeps your current -BW behavior }
  ShortPos := 0;
  OptString := '';

  ErrorMsg := '';
  ErrorOpt := '';
  ErrorIndex := -1;
end;

destructor TGetOpt.Done;
var
  I : Integer;
  L : PLongOpt;
begin
  if LongOpts <> nil then
  begin
    for I := 0 to LongOpts^.Count - 1 do
    begin
      L := LongOpts^.At(I);
      if L <> nil then
      begin
        if L^.Name <> nil then DisposeStr(L^.Name);
        Dispose(L);
      end;
    end;
    Dispose(LongOpts, Done);
    LongOpts := nil;
  end;

  if Args <> nil then
  begin
    Dispose(Args, Done);
    Args := nil;
  end;

  if NonOptions <> nil then
  begin
    Dispose(NonOptions, Done);
    NonOptions := nil;
  end;
end;

procedure TGetOpt.Clear;
var
  I : Integer;
  L : PLongOpt;
begin
  if Args <> nil then Args^.FreeAll;
  if NonOptions <> nil then NonOptions^.FreeAll;

  if LongOpts <> nil then
  begin
    for I := 0 to LongOpts^.Count - 1 do
    begin
      L := LongOpts^.At(I);
      if L <> nil then
      begin
        if L^.Name <> nil then DisposeStr(L^.Name);
        Dispose(L);
      end;
    end;
    LongOpts^.DeleteAll;
  end;

  CurrentIndex := 0;
  EndOfOptions := False;

  ShortPos := 0;
  OptString := '';

  ErrorMsg := '';
  ErrorOpt := '';
  ErrorIndex := -1;
end;

procedure TGetOpt.AddArg(const S: String);
begin
  Args^.Insert(NewStr(S));
end;

procedure TGetOpt.SetShortMode(Mode: TShortMode);
begin
  ShortMode := Mode;
  ShortPos := 0;
end;

procedure TGetOpt.SetOptString(const S: String);
begin
  OptString := S;
end;

procedure TGetOpt.AddLongOption(const Name: String; HasArg: Boolean);
var
  L : PLongOpt;
begin
  New(L);
  L^.Name := NewStr(Name);
  L^.HasArg := HasArg;
  LongOpts^.Insert(L);
end;

procedure TGetOpt.SetError(const Msg, Opt: String);
begin
  ErrorMsg := Msg;
  ErrorOpt := Opt;
  ErrorIndex := CurrentIndex;
end;

function TGetOpt.IsOptionLike(const S: String): Boolean;
begin
  IsOptionLike := (Length(S) > 0) and ((S[1] = '-') or (S[1] = '/'));
end;

function TGetOpt.FindLongOpt(const Name: String; var HasArg: Boolean): Boolean;
var
  I : Integer;
  L : PLongOpt;
begin
  FindLongOpt := False;
  HasArg := False;
  if LongOpts = nil then Exit;

  for I := 0 to LongOpts^.Count - 1 do
  begin
    L := LongOpts^.At(I);
    if (L <> nil) and (L^.Name <> nil) then
    begin
      if L^.Name^ = Name then
      begin
        HasArg := L^.HasArg;
        FindLongOpt := True;
        Exit;
      end;
    end;
  end;
end;

function TGetOpt.ShortKnown(C: Char): Boolean;
begin
  { a short option is "known" if it appears in OptString }
  ShortKnown := (OptString <> '') and (Pos(C, OptString) > 0);
end;

function TGetOpt.ShortNeedsArg(C: Char): Boolean;
var
  P : Integer;
begin
  ShortNeedsArg := False;
  if OptString = '' then Exit;
  P := Pos(C, OptString);
  if P > 0 then
    if (P < Length(OptString)) and (OptString[P + 1] = ':') then
      ShortNeedsArg := True;
end;

function TGetOpt.ShouldGroupToken(const S: String): Boolean;
var
  I : Integer;
  C : Char;
begin
  { S starts with '-' and length>1 }
  ShouldGroupToken := False;

  if ShortMode = smGroup then
  begin
    ShouldGroupToken := True;
    Exit;
  end;

  if ShortMode = smWord then
  begin
    ShouldGroupToken := False;
    Exit;
  end;

  { smAuto: group only if EVERY char after '-' is a known short option }
  if OptString = '' then
  begin
    ShouldGroupToken := False;
    Exit;
  end;

  for I := 2 to Length(S) do
  begin
    C := S[I];

    { stop auto-grouping if you hit an '=' (we handle -o=value separately) }
    if C = '=' then
    begin
      ShouldGroupToken := False;
      Exit;
    end;

    if not ShortKnown(C) then
    begin
      ShouldGroupToken := False;
      Exit;
    end;

    { if an option requires an arg, it MUST be the last one in a grouped token }
    if ShortNeedsArg(C) and (I < Length(S)) then
    begin
      { e.g. -ab: where b needs arg cannot be followed by more letters }
      ShouldGroupToken := False;
      Exit;
    end;
  end;

  ShouldGroupToken := True;
end;

function TGetOpt.NextOption(var Opt, Value: String): Boolean;
var
  Arg     : PString;
  S       : String;
  EqPos   : Integer;
  HasArg  : Boolean;
  NextArg : PString;
  C       : Char;
begin
  Opt := '';
  Value := '';
  ErrorMsg := '';
  ErrorOpt := '';
  ErrorIndex := -1;

  NextOption := False;

  while CurrentIndex < Args^.Count do
  begin
    Arg := Args^.At(CurrentIndex);
    if Arg = nil then Exit;
    S := Arg^;

    { if currently processing a grouped token -abc }
    if (ShortPos > 0) then
    begin
      if ShortPos <= Length(S) then
      begin
        C := S[ShortPos];
        Opt := C;
        Value := '';
        Inc(ShortPos);

        if ShortNeedsArg(C) then
        begin
          { remainder of same token: -ovalue }
          if ShortPos <= Length(S) then
          begin
            Value := Copy(S, ShortPos, Length(S));
            ShortPos := 0;
            Inc(CurrentIndex);
          end
          else
          begin
            { next token }
            if (CurrentIndex + 1) < Args^.Count then
            begin
              NextArg := Args^.At(CurrentIndex + 1);
              if (NextArg <> nil) and not IsOptionLike(NextArg^) then
              begin
                Value := NextArg^;
                Inc(CurrentIndex, 2);
                ShortPos := 0;
              end
              else
              begin
                SetError('Missing argument for option', Opt);
                Inc(CurrentIndex);
                ShortPos := 0;
              end;
            end
            else
            begin
              SetError('Missing argument for option', Opt);
              Inc(CurrentIndex);
              ShortPos := 0;
            end;
          end;
        end
        else
        begin
          if ShortPos > Length(S) then
          begin
            ShortPos := 0;
            Inc(CurrentIndex);
          end;
        end;

        NextOption := True;
        Exit;
      end
      else
      begin
        ShortPos := 0;
        Inc(CurrentIndex);
        Continue;
      end;
    end;

    { after "--", everything is non-option }
    if EndOfOptions then
    begin
      NonOptions^.Insert(NewStr(S));
      Inc(CurrentIndex);
      Continue;
    end;

    if S = '--' then
    begin
      EndOfOptions := True;
      Inc(CurrentIndex);
      Continue;
    end;

    { long options }
    if (Length(S) > 2) and (S[1] = '-') and (S[2] = '-') then
    begin
      EqPos := Pos('=', S);
      if EqPos > 0 then
      begin
        Opt := Copy(S, 3, EqPos - 3);
        Value := Copy(S, EqPos + 1, Length(S));
        Inc(CurrentIndex);
        NextOption := True;
        Exit;
      end
      else
      begin
        Opt := Copy(S, 3, Length(S));
        Value := '';

        if FindLongOpt(Opt, HasArg) and HasArg then
        begin
          if (CurrentIndex + 1) < Args^.Count then
          begin
            NextArg := Args^.At(CurrentIndex + 1);
            if (NextArg <> nil) and not IsOptionLike(NextArg^) then
            begin
              Value := NextArg^;
              Inc(CurrentIndex, 2);
              NextOption := True;
              Exit;
            end;
          end;

          SetError('Missing argument for option', Opt);
          Inc(CurrentIndex);
          NextOption := True;
          Exit;
        end;

        { allow --opt value if next token isn't option-like }
        if (CurrentIndex + 1) < Args^.Count then
        begin
          NextArg := Args^.At(CurrentIndex + 1);
          if (NextArg <> nil) and not IsOptionLike(NextArg^) then
          begin
            Value := NextArg^;
            Inc(CurrentIndex, 2);
            NextOption := True;
            Exit;
          end;
        end;

        Inc(CurrentIndex);
        NextOption := True;
        Exit;
      end;
    end;

    { DOS style: /opt, /opt:value, /opt=value }
    if (Length(S) > 1) and (S[1] = '/') then
    begin
      EqPos := Pos(':', S);
      if EqPos = 0 then EqPos := Pos('=', S);

      if EqPos > 0 then
      begin
        Opt := Copy(S, 2, EqPos - 2);
        Value := Copy(S, EqPos + 1, Length(S));
      end
      else
      begin
        Opt := Copy(S, 2, Length(S));
        Value := '';
      end;

      Inc(CurrentIndex);
      NextOption := True;
      Exit;
    end;

    { '-' short options or word switches }
    if (Length(S) > 1) and (S[1] = '-') then
    begin
      { handle -o=value special case in grouped modes }
      EqPos := Pos('=', S);
      if EqPos = 3 then
      begin
        Opt := S[2];
        Value := Copy(S, 4, Length(S));
        Inc(CurrentIndex);
        NextOption := True;
        Exit;
      end;

      if ShouldGroupToken(S) then
      begin
        ShortPos := 2;
        Continue;
      end
      else
      begin
        { word mode behavior }
        EqPos := Pos('=', S);
        if EqPos > 0 then
        begin
          Opt := Copy(S, 2, EqPos - 2);
          Value := Copy(S, EqPos + 1, Length(S));
          Inc(CurrentIndex);
          NextOption := True;
          Exit;
        end;

        Opt := Copy(S, 2, Length(S));
        Value := '';

        if (CurrentIndex + 1) < Args^.Count then
        begin
          NextArg := Args^.At(CurrentIndex + 1);
          if (NextArg <> nil) and not IsOptionLike(NextArg^) then
          begin
            Value := NextArg^;
            Inc(CurrentIndex, 2);
            NextOption := True;
            Exit;
          end;
        end;

        Inc(CurrentIndex);
        NextOption := True;
        Exit;
      end;
    end;

    { non-option }
    NonOptions^.Insert(NewStr(S));
    Inc(CurrentIndex);
  end;
end;

end.
