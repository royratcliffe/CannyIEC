(* --- Interface --- *)
FUNCTION_BLOCK WordStash
VAR_INPUT
	EN : BOOL;
	(* Mask to select which bits to commit; 1 = commit, 0 = keep stashed. *)
	CommitMask_u16 : WORD := 16#FFFF;
END_VAR
VAR_OUTPUT
	ENO : BOOL;
END_VAR
VAR
	Lo_fb, Hi_fb : ByteStash;
END_VAR

(* --- Implementation --- *)
ENO := FALSE;
IF EN THEN
	IF Commit(CommitMask_u16) <> WORD#0 THEN
		ENO := TRUE;
	END_IF;
END_IF;
