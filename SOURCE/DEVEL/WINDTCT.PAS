{


        System Configuration Editor
        Version 1.0
        Written by Antony Gordon
        Copyright 2003 AGE Software

        ----------------------------------

    This file is part of System Configuration Editor.
    System Configuration Editor is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.
    System Configuration Editor is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.
    You should have received a copy of the GNU General Public License
    along with System Configuration Editor.  If not, see <http://www.gnu.org/licenses/>.

        ----------------------------------

        Filename: WINDTCT.PAS
        Contains code to detect if Windows is running

}
unit WinDetect;

interface

function GetWindowsVersion : word;

implementation

uses Dos;

const
  NO_WIN        = $00;          { No Windows running }
  W_386_X       = $01;          { Windows/386 2.x running }

function GetWindowsVersion : word;
var
  r : registers;

begin
  r.ax := $1600;
  intr($2f, r);
  case r.al of
    0 : GetWindowsVersion := $FFFF;
    1, $FF : GetWindowsVersion := $0002;
  else
    GetWindowsVersion := r.ax;
  end;
end;

end.