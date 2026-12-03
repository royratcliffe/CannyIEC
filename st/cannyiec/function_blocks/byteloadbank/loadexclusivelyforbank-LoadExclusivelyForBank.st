(* --- Interface --- *)
METHOD LoadExclusivelyForBank : BOOL
VAR_INPUT
	(* Bank to load exclusively. *)
	bank : LOAD_BANK;
	(* Bits to set exclusively. *)
	set_u8 : BYTE;
END_VAR
VAR
	load : ByteSetReset;
END_VAR

(* --- Implementation --- *)
(* Load a bank that exclusively sets the specified bits. The set bits OR
   with the stash. The reset bits AND with the stash. This presumes that
   resets apply before sets. *)
load.Set_u8            := set_u8;
load.Reset_u8          := set_u8;
LoadExclusivelyForBank := LoadForBank(bank, load);
