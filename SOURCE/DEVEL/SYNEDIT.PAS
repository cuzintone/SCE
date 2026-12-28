unit SyntaxEditor;

interface

uses
  Views, Editors;

type
  PSyntaxEditor = ^TSyntaxEditor;
  TSyntaxEditor = object(TEditor)
    procedure Draw; virtual;
  end;

type
  TTokenType = (
    ttNone,
    ttKeyword,
    ttIdentifier,
    ttString,
    ttComment,
    ttNumber,
    ttSymbol
  );

 type
  TLineState = record
    InString: Boolean;
    InComment: Boolean;
  end;

const
  coKeyword     = $1E;
  coComment     = $2A;
  coString      = $1F;
  coDefaultText = $1B;

  TokenColors: array[TTokenType] of Byte = (
    coDefaultText,  { ttNone }
    coKeyword,      { ttKeyword }
    coDefaultText,  { ttIdentifier }
    coString,       { ttString    }
    coComment,      { ttComment }
    $1D,            { ttNumber (Light Magenta) }
    $1B             { ttSymbol }
  );



implementation

uses SynCfg, SEUtil;

const
  PascalKeywords: array[1..10] of string[10] = (
    'begin', 'end', 'var', 'const', 'procedure',
    'function', 'type', 'if', 'then', 'else'
  );

(* function IsKeyword(const Token: string): Boolean;
var
  K: Integer;
begin
  IsKeyWord := False;
  for K := Low(PascalKeywords) to High(PascalKeywords) do
    if Token = PascalKeywords[K] then
    begin
      IsKeyWord := True;
      Exit;
    end;
end; *)

procedure TSyntaxEditor.Draw;
var
  B: TDrawBuffer;
  Line: string;
  Y, I, Start: Integer;
  LineState: TLineState;
  Ch: Char;

  function NextToken(var TokenType: TTokenType; var Len: Integer): Boolean;
  var
    WordStr: string;
    Result : boolean;
  begin
    Result := False;
    Len := 1;
    if I > Length(Line) then Exit;

    Ch := Line[I];

    if LineState.InString then
    begin
      TokenType := ttString;
      repeat
        Inc(I);
      until (I > Length(Line)) or (Line[I] = '''');
      if (I <= Length(Line)) then Inc(I);
      Len := I - Start;
      LineState.InString := False;
      Result := True;
    end
    else if LineState.InComment then
    begin
      TokenType := ttComment;
      while (I <= Length(Line)) and not ((Line[I] = '}') or ((Line[I] = '*')
        and (I < Length(Line)) and (Line[I + 1] = ')'))) do
        Inc(I);
      if I <= Length(Line) then
      begin
        if Line[I] = '}' then Inc(I)
        else if (Line[I] = '*') and (I < Length(Line)) and (Line[I + 1] = ')') then Inc(I, 2);
        LineState.InComment := False;
      end;
      Len := I - Start;
      Result := True;
    end
    else if Ch = '''' then
    begin
      LineState.InString := True;
      Inc(I);
      TokenType := ttString;
      Result := NextToken(TokenType, Len);
    end
    else if (Ch = '{') or ((Ch = '(') and (I < Length(Line)) and (Line[I + 1] = '*')) then
    begin
      LineState.InComment := True;
      if Ch = '{' then Inc(I)
      else Inc(I, 2);
      TokenType := ttComment;
      Result := NextToken(TokenType, Len);
    end
    else if Ch in ['A'..'Z', 'a'..'z', '_'] then
    begin
      TokenType := ttIdentifier;
      while (I <= Length(Line)) and (Line[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_']) do Inc(I);
      WordStr := LowerCase(Copy(Line, Start, I - Start));
      if IsKeyword(WordStr) then TokenType := ttKeyword;
      Len := I - Start;
      Result := True;
    end
    else if Ch in ['0'..'9'] then
    begin
      TokenType := ttNumber;
      while (I <= Length(Line)) and (Line[I] in ['0'..'9', '.', 'E', 'e', '+', '-']) do Inc(I);
      Len := I - Start;
      Result := True;
    end
    else
    begin
      TokenType := ttSymbol;
      Inc(I);
      Len := 1;
      Result := True;
    end;
    NextToken := Result;
  end;

var
  TokenType: TTokenType;
  TokenLen: Integer;
begin
  FillChar(LineState, SizeOf(LineState), 0);
  for Y := 0 to Size.Y - 1 do
  begin
    Line := GetLine(Delta.Y + Y);
    MoveChar(B, ' ', coDefaultText, Size.X);

    I := 1;
    while I <= Length(Line) do
    begin
      Start := I;
      if NextToken(TokenType, TokenLen) then
      begin
        MoveChar(B[Start - 1], Line[Start], GetTokenColor('keyword'), TokenLen);

      end
      else
        Inc(I);
    end;

    WriteLine(0, Y, Size.X, 1, B);
  end;
end;


end.
