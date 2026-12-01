(* --- Interface --- *)
(*
================================================================================
Function Block Method : TalkBack_REAL.Acc

Purpose:
    Adds a REAL sample to the rolling history and statistical accumulator.

Application:
    Call once for each incoming sample to include it in the running statistics.

Operation:
    1. If the ring buffer is full, discard the oldest entry to make room.
    2. Claim a buffer slot, update the accumulator, store the sample, and
       commit the entry.

Inputs:
    x - Sample to add.

Outputs:
    None.

InOut:
    None.

Return Value:
    BOOL - TRUE if the sample was committed to the history; FALSE if a buffer
           slot could not be claimed, committed, or its offset was outside the
           sample array.

Assumptions:
    - Each accepted sample is represented by one entry in the history.

Limitations:
    - The history has a fixed capacity of 128 samples. Adding a sample to a
      full buffer discards the oldest entry.

Dependencies:
    - TalkBack_REAL.Cap.
    - StatisticalAccumulator_REAL.
    - ring_buf.

Example:

    xAdded := fbTalkBack.Acc(x := rSample);

Revision History:
    ----------------------------------------------------------------------------
    Date         Version  Author           Description
    ----------------------------------------------------------------------------
    30/11/2026   1.0      CannyIEC         Documented existing behaviour
    ----------------------------------------------------------------------------

SPDX-License-Identifier: MIT
================================================================================
*)
METHOD Acc : BOOL
VAR_INPUT
	x : REAL;
END_VAR
VAR
	offset : RING_BUF_BASE;
	capped : BOOL;
END_VAR

(* --- Implementation --- *)
Acc := FALSE;

IF buf.is_full THEN
	capped := Cap(buf.used_space - 1);
END_IF

IF NOT buf.put_claim(claim_size := 1, offset => offset) = 1 THEN
	RETURN;
END_IF

IF LOWER_BOUND(reals, 1) > offset OR offset > UPPER_BOUND(reals, 1) THEN
	RETURN;
END_IF

sac.Acc(x);
reals[offset] := x;
Acc           := buf.put_ack(1);
