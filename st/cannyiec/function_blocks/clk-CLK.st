(* --- Interface --- *)
(*
Generates a repeating clock signal with independently configured high and low durations.
When EN is FALSE, Q holds its last state.
Truth/state table:
EN    | Current phase | Q behaviour | Next change
FALSE | Any           | Hold        | None while disabled
TRUE  | Low           | FALSE       | TRUE after PTHI
TRUE  | High          | TRUE        | FALSE after PTLO
*)
FUNCTION_BLOCK CLK
VAR_INPUT
	EN   : BOOL := TRUE; (* Enables clock timing. *)
	PTHI : TIME;         (* Duration of the high phase. *)
	PTLO : TIME := PTHI; (* Duration of the low phase. *)
END_VAR
VAR_OUTPUT
	Q : BOOL; (* Clock output; TRUE during the high phase. *)
END_VAR
VAR
	tHi : TON;
	tLo : TON;
END_VAR

(* --- Implementation --- *)
IF EN THEN
	tHi(IN := NOT tLo.Q, PT := PTHI);
	tLo(IN := tHi.Q, PT := PTLO);
END_IF

Q := tHi.Q;
