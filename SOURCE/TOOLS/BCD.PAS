(*
        BCD Unit

        Purpose: Functions for dealing with BCD representations
        FILENAME: BCD.PAS

*)

unit BCD;

interface


function BCD_ASC(bcd : byte) : word;
function BCD_Bin(bcd : byte) : word;
function ASC_BCD(hi, lo : byte) : word;
function Bin_BCD(bin : byte) : word;

implementation

function BCD_ASC;

begin
  asm
    xor ah, ah
    mov al, bcd
    mov cl, 4
    shl ax, cl
    shr al, cl
    xchg ah, al
    add ax, $3030
    mov @Result, ax
  end;
end;


function BCD_Bin;
begin
  asm
    xor ah, ah
    mov al, bcd
    mov cl, 4
    shl ax, cl
    shr al, cl
    xor bx, bx
    xchg bl, al
    xchg ah, al
    mov ch, 10
    mul ch
    add ax, bx
    mov @Result, ax
  end;
end;


function ASC_BCD;
begin
  asm
    mov ah, hi
    mov al, lo
    and ax, $0f0f
    mov cl, 4
    shl al, cl
    shr ax, cl
    mov @Result, ax
  end;
end;


function Bin_BCD;
begin
  asm
    mov al, bin
    aam
    mov cl, 4
    shl al, cl
    shr ax, cl
    mov @Result, ax
  end;
end;

begin
  {$IFDEF Debug}
  writeln('Loading BCD Support module...');
  {$endif}
end.