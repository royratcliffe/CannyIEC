(* --- Interface --- *)
METHOD BanksForLoad : DINT
VAR_INPUT
	load : BYTE;
END_VAR
VAR_IN_OUT
	banks : ARRAY[*] OF LOAD_BANK;
END_VAR
VAR
	tail      : CONS_REG := head;
	setReset  : ByteSetReset;
	bankIndex : DINT := LOWER_BOUND(banks, 1);
	bankCount : DINT := 0;
END_VAR

(* --- Implementation --- *)
(* It does not make sense to ask for "a" bank, since there may be
   multiple banks that satisfy the load condition, or none at all.
   Instead, this method collates all banks that satisfy the load
   condition, into the provided array, and returns the count of such
   banks. *)
WHILE tail <> CONS_NIL DO
	setReset := ByteBankLoads[tail AND CONS_MAX];

	(* Matching the load condition requires that all bits set in the
	   load's Set mask are also set in the input load, and that none of
	   the bits in the load's Reset mask are set in the input load. *)
	IF (load AND setReset.Set_u8) = setReset.Set_u8 AND (load AND NOT setReset.Reset_u8) = 0 THEN
		IF bankIndex <= UPPER_BOUND(banks, 1) THEN
			banks[bankIndex] := TO_SINT(ByteBankLoadHeap.car(tail));
			bankIndex        := bankIndex + 1;
		END_IF

		bankCount := bankCount + 1;
	END_IF

	tail := ByteBankLoadHeap.cdr(tail);
END_WHILE

BanksForLoad := bankCount;
