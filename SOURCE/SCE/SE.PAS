(*
        System Configuration Editor
        Version 1.00

        Copyright (C) AGE Software
        All rights reserved

        Purpose: Start up code.
        FILENAME: SE.PAS

*)
{$M 8192,8192,655360}
{$X+,S-}


uses App, Dos, seui, seconst, Strings, Drivers;


{ Main execution portion }
begin
(*
  Let's make the following assumptions -
     1. You can't directly write to video memory
     2. We are using a color video adapter
     3. We are in color mode
*)
  if Lo(DosVersion) < 3 then begin
    PrintStr('System Config Editor requires DOS 3.0 or higher'#13#10);
    halt(erDosVersion);
  end;
  PrintStr('System Configuration Editor'#13#10);
  PrintStr(#9+Copy(RCSRev,2,(Length(RCSRev) - 2))+#13#10);

  Application := New(PSCApp, Init);
  Application^.Run;
  Dispose(Application, Done);
end.
