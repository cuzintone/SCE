program BuildGen;

uses
  BuildNum, Objects;

var
  B: PBuildNumber;
  S: PBufStream;
  FileName: String;

begin
  FileName := 'buildnum.dat';
  RegisterBuildNumber;

  { Try opening existing data file }
  S := New(PBufStream, Init(FileName, stOpen, 1024));

  if S^.Status <> stOk then
  begin
    Dispose(S, Done);
    S := New(PBufStream, Init(FileName, stCreate, 1024));
    B := New(PBuildNumber, Init);
    B^.Increment;
    S^.Put(B);
    Writeln('Created initial build number: ', B^.Current);
  end
  else
  begin
    B := PBuildNumber(S^.Get);
    Writeln('Loaded existing build number: ', B^.Current);
  end;

  if (ParamCount > 0) and (ParamStr(1) = '-new') then
  begin
    B^.Increment;
    S^.Seek(0);
    S^.Put(B);
    Writeln('New build number generated: ', B^.Current);
  end;

  { Always write version.inc }
  B^.WriteInclude('version.inc');
  Writeln('version.inc written with build: ', B^.Current);

  Dispose(B, Done);
  Dispose(S, Done);
end.
