(* --- Interface --- *)
METHOD DeEnergise : BOOL
VAR_INPUT
	bank : LOAD_BANK;
END_VAR
VAR
	tail         : CONS_REG;
	load, unload : LongSetReset;
END_VAR

(* --- Implementation --- *)
DeEnergise := FALSE;
tail       := FindBank(bank);

IF tail = CONS_NIL THEN
	RETURN;
END_IF

load             := LongBankLoads[tail AND CONS_MAX];
unload.Set_u32   := NOT load.Reset_u32;
unload.Reset_u32 := NOT load.Set_u32;
DeEnergise       := longStash.Stash(unload) <> 0;
