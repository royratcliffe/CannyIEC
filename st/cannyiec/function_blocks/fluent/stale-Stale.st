(* --- Interface --- *)
METHOD Stale
VAR_INPUT
	tAfter : SYSTIME;
END_VAR

(* --- Implementation --- *)
IF KnownSince >= tAfter THEN
	eTrivalent := Trivalent.unknown;
END_IF
