(*
        System Configuration Editor
        Version 1.00

        Copyright (C) AGE Software
        All rights reserved

        Purpose: Utility functions
        FILENAME: SEUTIL.PAS

*)

unit SEUtil;

interface

function Trim(S: String) : String;
function UpCaseStr(S : String) : String;
function LowerCase(S : String) : string;
function IntToStr(N : Integer) : String;

implementation

function IntToStr(N : Integer) : String;
var
 S : String;
begin
  Str(N, S);
  IntToStr := S;
end;

function Trim(S: String) : String;
var
  i, startPos, endPos : integer;

begin
  startPos := 1;
  while (startPos <= Length(S)) and (S[startPos] = ' ') do
    Inc(startPos);

  endPos := Length(S);
  while (endPos >= startPos) and (S[endPos] = ' ') do
    Dec(endPos);

  Trim := Copy(S, startPos, endPos - startPos + 1);

end;

function UpCaseStr(S : String) : String;
var
  I : Integer;

begin
  for I := 1 to Length(s) do
    S[I] := UpCase(S[I]);
  UpCaseStr := S;
end;

function LowerCase(S : String) : string;
var
  I : Integer;

begin
  for i := 1 to Length(S) do
    begin
      if (S[i] >= 'A') and (S[i]<= 'Z') then
        S[i] := chr(ord(S[i]) + 32);
    end;
  LowerCase := S;
end;

end.