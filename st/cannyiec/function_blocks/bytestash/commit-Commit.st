(* --- Interface --- *)
METHOD Commit : BYTE
VAR_INPUT
	(* Mask to select which bits to commit; 1 = commit, 0 = keep stashed. *)
	Mask_u8 : BYTE := 16#FF;
END_VAR

(* --- Implementation --- *)
Commit := Committing AND Mask_u8;
(* Update Committed_u8 based on the mask: keep the bits from the stashed
   where the mask is set, and keep the bits from committed where the
   mask is not set. *)
Committed_u8 := (Stashed_u8 AND Mask_u8) OR (Committed_u8 AND NOT Mask_u8);
