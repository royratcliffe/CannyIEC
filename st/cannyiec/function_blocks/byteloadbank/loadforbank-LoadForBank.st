(* --- Interface --- *)
METHOD LoadForBank : BOOL
VAR_INPUT
	(* Bank to associate with the load. *)
	bank : LOAD_BANK;
	(* Set and reset bit masks for the bank. *)
	load : ByteSetReset;
END_VAR
VAR
	tail : CONS_REG;
END_VAR

(* --- Implementation --- *)
(* Add the bank and load to the free heap when a cell is available.
   Return TRUE only when the load was added. *)
LoadForBank := FALSE;
tail        := ByteBankLoadHeap.collect();

IF tail = CONS_NIL THEN
	RETURN;
END_IF

ByteBankLoadHeap.cons(head, tail);
ByteBankLoadHeap.rplaca(head, TO_USINT(bank));
ByteBankLoads[head AND CONS_MAX] := load;
LoadForBank                      := TRUE;
