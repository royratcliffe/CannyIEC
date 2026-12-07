(* --- Interface --- *)
(*
================================================================================
Function Block Method : LongStash.Commit

Purpose:
    Commits selected bits of the staged DWORD and reports the selected bits
    that differ from the previously committed value.

Application:
    Use to obtain the change mask and advance the selected committed bits to
    their staged values.

Operation:
    1. Commit the low and high WordStash values using the corresponding halves
       of Mask_u32.
    2. Reassemble their masked change masks in their original DWORD positions.

Inputs:
    Mask_u32 - Selects bits to commit; 1 commits the stashed bit, while 0
               leaves the committed bit unchanged. Defaults to all bits set.

Outputs:
    None.

InOut:
    None.

Return Value:
    DWORD - Mask of changed bits that were selected for commit. Unselected
            bits are zero.

Assumptions:
    - The LongStash instance retains its staged and committed values between
      calls.

Limitations:
    - Changes to unselected bits remain pending. A later call with a mask that
      selects those bits can report them even if no further staging changes
      occur.

Dependencies:
    - WordStash.Commit method.

Example:
    dwChanged := fbLongStash.Commit();

Revision History:
    ----------------------------------------------------------------------------
    Date         Version  Author           Description
    ----------------------------------------------------------------------------
    06/11/2026   1.0      CannyIEC         Documented existing behaviour
    ----------------------------------------------------------------------------

SPDX-License-Identifier: MIT
================================================================================
*)
METHOD Commit : DWORD
VAR_INPUT
	(* Mask to select which bits to commit; 1 = commit, 0 = keep stashed. *)
	Mask_u32 : DWORD := 16#FFFF_FFFF;
END_VAR

(* --- Implementation --- *)
Commit := WORD_TO_DWORD(Lo_fb.Commit(TO_WORD(Mask_u32))) OR SHL(WORD_TO_DWORD(Hi_fb.Commit(TO_WORD(SHR(Mask_u32, 16)))), 16);
