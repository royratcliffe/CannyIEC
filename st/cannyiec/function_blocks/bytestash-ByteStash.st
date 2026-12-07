(* --- Interface --- *)
(*
================================================================================
Function Block : ByteStash

Purpose:
    Maintains a byte-sized stash and reports when its committed value changes.

Application:
    Use to stage byte updates through the Stash, Set, and Reset
    methods, then detect committed changes by enabling the function block.

Operation:
    1. Method calls update the internal stashed byte.
    2. When EN is TRUE, Commit compares the selected stashed bits with the
       previously committed byte and updates only those committed bits.
    3. ENO is set TRUE when Commit reports a non-zero changed-bit mask, and is
       otherwise cleared each scan.

Inputs:
    EN            - Enables commit processing for this scan.
    CommitMask_u8 - Selects bits to commit; 1 commits the stashed bit, while
                    0 leaves the committed bit unchanged. Defaults to all
                    bits set.

Outputs:
    ENO - Set TRUE when a commit reports a changed byte.

Assumptions:
    - Stash operations are made through the function block's methods.
    - The function block instance retains its state between calls.

Limitations:
    - ENO indicates whether any selected bit changed, not which individual
      bits changed.

Dependencies:
    - ByteSetReset structure for the Stash method input.

Example:
    fbByteStash(EN := xEnable);
    xChanged := fbByteStash.ENO;
================================================================================
*)
FUNCTION_BLOCK ByteStash
VAR_INPUT
	EN : BOOL;
	(* Mask to select which bits to commit; 1 = commit, 0 = keep stashed. *)
	CommitMask_u8 : BYTE := 16#FF;
END_VAR
VAR_OUTPUT
	ENO : BOOL;
END_VAR
VAR
	Stashed_u8   : BYTE;
	Committed_u8 : BYTE;
END_VAR

(* --- Implementation --- *)
ENO := FALSE;
IF EN THEN
	IF Commit(CommitMask_u8) <> BYTE#0 THEN
		ENO := TRUE;
	END_IF;
END_IF;
