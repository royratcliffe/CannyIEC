(* --- Interface --- *)
METHOD Commit : WORD
VAR_INPUT
	(* Mask to select which bits to commit; 1 = commit, 0 = keep stashed. *)
	Mask_u16 : WORD := 16#FFFF;
END_VAR

(* --- Implementation --- *)
Commit := BYTE_TO_WORD(Lo_fb.Commit(TO_BYTE(Mask_u16))) OR SHL(BYTE_TO_WORD(Hi_fb.Commit(TO_BYTE(SHR(Mask_u16, 8)))), 8);
