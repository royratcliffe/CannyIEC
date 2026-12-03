(* --- Interface --- *)
METHOD DeEnergise : BOOL
VAR_INPUT
	bank : LOAD_BANK;
END_VAR
VAR
	tail : CONS_REG;
	load : ByteSetReset;
END_VAR

(* --- Implementation --- *)
DeEnergise := FALSE;
tail       := FindBank(bank);

IF tail = CONS_NIL THEN
	RETURN;
END_IF

load           := ByteBankLoads[tail AND CONS_MAX];
load.Set_u8    := NOT load.Set_u8;
load.Reset_u8  := NOT load.Reset_u8;
DeEnergise     := byteStash.Stash(load) <> 0;
