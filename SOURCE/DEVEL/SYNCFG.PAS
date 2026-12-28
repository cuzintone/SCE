unit SynCfg;

interface

uses
  Dos, Objects;

type
  TSyntaxColors = record
    Comment: Byte;
    String_: Byte;
    Number: Byte;
    Identifier: Byte;
    Symbol: Byte;
  end;

procedure LoadSyntaxConfig(const FileName: string);
function GetTokenColor(TokenType: string): Byte;
function IsKeyword(const Token: string): Boolean;

var
  SyntaxColors: TSyntaxColors;

implementation

uses SEUtil, Strings;

const
  MaxKeywords = 100;
var
  KeywordList: array[1..MaxKeywords] of record
    Word: string[20];
    Color: Byte;
  end;
  KeywordCount: Integer;


procedure LoadSyntaxConfig(const FileName: string);
var
  F: Text;
  Line, Token, Value: string;
  Mode: string;
  P: Integer;

  function HexToByte(S: string): Byte;
  var V: Integer;
  begin
    Val(S, V, P);
    HexToByte := Byte(V);
  end;

begin
  Assign(F, FileName);
  Reset(F);
  Mode := '';
  while not Eof(F) do
  begin
    ReadLn(F, Line);
    Line := Trim(Line);
    if Line = '' then Continue;
    if Line[1] = ';' then Continue;

    if (Line[1] = '[') and (Line[Length(Line)] = ']') then
    begin
      Mode := LowerCase(Copy(Line, 2, Length(Line) - 2));
      Continue;
    end;

    P := Pos('=', Line);
    if P > 0 then
    begin
      Token := LowerCase(Trim(Copy(Line, 1, P - 1)));
      Value := Trim(Copy(Line, P + 1, Length(Line)));

      if Mode = 'keywords' then
      begin
        if KeywordCount < MaxKeywords then
        begin
          Inc(KeywordCount);
          KeywordList[KeywordCount].Word := Token;
          KeywordList[KeywordCount].Color := HexToByte(Value);
        end;
      end
      else if Mode = 'colors' then
      begin
        if Token = 'comment' then SyntaxColors.Comment := HexToByte(Value)
        else if Token = 'string' then SyntaxColors.String_ := HexToByte(Value)
        else if Token = 'number' then SyntaxColors.Number := HexToByte(Value)
        else if Token = 'identifier' then SyntaxColors.Identifier := HexToByte(Value)
        else if Token = 'symbol' then SyntaxColors.Symbol := HexToByte(Value);
      end;
    end;
  end;
  Close(F);
end;

function GetTokenColor(TokenType: string): Byte;
begin
  TokenType := LowerCase(TokenType);
  if TokenType = 'comment' then GetTokenColor := SyntaxColors.Comment
  else if TokenType = 'string' then GetTokenColor := SyntaxColors.String_
  else if TokenType = 'number' then GetTokenColor := SyntaxColors.Number
  else if TokenType = 'identifier' then GetTokenColor := SyntaxColors.Identifier
  else if TokenType = 'symbol' then GetTokenColor := SyntaxColors.Symbol
  else GetTokenColor := SyntaxColors.Identifier;
end;

function IsKeyword(const Token: string): Boolean;
var
  I: Integer;
begin
  for I := 1 to KeywordCount do
    if KeywordList[I].Word = Token then
    begin
      IsKeyWord := True;
      Exit;
    end;
  IsKeyWord := False;
end;

end.
