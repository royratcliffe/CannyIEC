(* --- Interface --- *)
(*
================================================================================
Function Block Method : TalkBack_REAL.Cap

Purpose:
    Limits the rolling history to a requested number of samples.

Application:
    Called by TalkBack_REAL when enabled and when Acc needs room in a full
    buffer. It may also be called directly to trim the history.

Operation:
    1. Discard oldest entries until the number of used entries is at most used.
    2. If a discarded sample may have been the current minimum or maximum,
       rebuild the accumulator from the remaining history.

Inputs:
    used - Maximum number of samples to leave in the history.

Outputs:
    None.

InOut:
    None.

Return Value:
    BOOL - TRUE if an entry was discarded or the statistics were rebuilt;
           otherwise FALSE.

Assumptions:
    - used does not exceed the 128-entry buffer capacity.

Limitations:
    - Trimming removes the oldest entries first.
    - The accumulator's minimum and maximum are not updated on removal; Gen
      rebuilds them only when a removed sample may have invalidated an extremum.

Dependencies:
    - TalkBack_REAL.Gen.
    - StatisticalAccumulator_REAL.Rev.
    - ring_buf.

Example:

    xChanged := fbTalkBack.Cap(used := 32);

Revision History:
    ----------------------------------------------------------------------------
    Date         Version  Author           Description
    ----------------------------------------------------------------------------
    30/11/2026   1.0      CannyIEC         Documented existing behaviour
    ----------------------------------------------------------------------------

SPDX-License-Identifier: MIT
================================================================================
*)
METHOD Cap : BOOL
VAR_INPUT
	used : RING_BUF_SIZE;
END_VAR
VAR
	offset       : RING_BUF_BASE;
	gened, acked : BOOL;
END_VAR

(* --- Implementation --- *)
(* Does IEC Structured Text perform short-circuit evaluation for AND conditions?
   No, it does not. A second condition is evaluated even if the first condition is FALSE. *)
WHILE buf.used_space > used DO
	IF buf.get_claim(1, offset => offset) <> 1 THEN
		EXIT;
	END_IF

	IF LOWER_BOUND(reals, 1) <= offset AND offset <= UPPER_BOUND(reals, 1) THEN
		IF sac.Rev(reals[offset]) THEN
			gened := gened OR Gen();
		END_IF
	END_IF

	(* Discard the claimed entry to reduce the used space. *)
	acked := acked OR buf.get_ack(1);
END_WHILE

Cap := gened OR acked;
