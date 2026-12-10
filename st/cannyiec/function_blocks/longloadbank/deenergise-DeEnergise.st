(* --- Interface --- *)
(*
============================================================================
Method : DeEnergise

Purpose:
    Reverses the load request for the specified bank and submits the resulting
    unload request to the long stash.

Operation:
    The bank is located in the load-bank list. If it is not present, the method
    returns FALSE. Otherwise, the set and reset values for the bank are
    exchanged and stashed as an unload request.
============================================================================
*)
METHOD DeEnergise : BOOL
VAR_INPUT
	/// Bank whose load request is to be removed.
	bank : LOAD_BANK;
END_VAR
VAR
	/// Registry entry identified for the requested bank.
	tail         : CONS_REG;
	/// Current load request and the derived unload request.
	load, unload : LongSetReset;
END_VAR

(* --- Implementation --- *)
(* Initialise failure as the default result. *)
DeEnergise := FALSE;
(* Resolve the bank to its registry entry. *)
tail       := FindBank(bank);

(* An unknown bank cannot be de-energised. *)
IF tail = CONS_NIL THEN
	RETURN;
END_IF

(* Read the bank load pattern and invert both 32-bit request halves. *)
load             := LongBankLoads[tail AND CONS_MAX];
unload.Set_u32   := NOT load.Reset_u32;
unload.Reset_u32 := NOT load.Set_u32;
(* Submit the unload request and report whether at least one bit was stashed. *)
DeEnergise       := longStash.Stash(unload) <> 0;
