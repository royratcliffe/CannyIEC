(* --- Interface --- *)
(*
================================================================================
Function Block Method : TalkBack_REAL.Gen

Purpose:
    Rebuilds the statistical accumulator from the samples in the history.

Application:
    Called after removing a sample that may have invalidated the minimum or
    maximum.

Operation:
    1. Clear the accumulator.
    2. Claim and accumulate each sample without removing it from the history.
    3. Release the claims while leaving the entries available for later use.

Inputs:
    None.

Outputs:
    None.

InOut:
    None.

Return Value:
    BOOL - Result of releasing the claimed history entries.

Assumptions:
    - The history entries and accumulator are kept in sync by Acc and Cap.

Limitations:
    - Rebuilding takes time proportional to the number of retained samples.

Dependencies:
    - StatisticalAccumulator_REAL.
    - ring_buf.

Example:

    xRebuilt := fbTalkBack.Gen();

Revision History:
    ----------------------------------------------------------------------------
    Date         Version  Author           Description
    ----------------------------------------------------------------------------
    30/11/2026   1.0      CannyIEC         Documented existing behaviour
    ----------------------------------------------------------------------------

SPDX-License-Identifier: MIT
================================================================================
*)
METHOD Gen : BOOL
VAR_INPUT
END_VAR
VAR
	offset : RING_BUF_BASE;
END_VAR

(* --- Implementation --- *)
sac.Clear();

WHILE buf.get_claim(1, offset => offset) = 1 DO
	IF LOWER_BOUND(reals, 1) <= offset AND offset <= UPPER_BOUND(reals, 1) THEN
		sac.Acc(reals[offset]);
	END_IF
END_WHILE

Gen := buf.get_ack(0);
