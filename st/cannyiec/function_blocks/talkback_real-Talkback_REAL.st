(* --- Interface --- *)
(*
================================================================================
Function Block : TalkBack_REAL

Purpose:
    Maintains a rolling REAL sample history and its statistical summary.

Application:
    Use for streaming REAL samples when only the most recent samples should
    contribute to the accumulator.

Operation:
    1. Call Acc for each new sample to append it to the history.
    2. While enabled, discard the oldest samples until the history contains
       at most usageLimit entries.
    3. Rebuild the statistics when a discarded sample may have been the
       minimum or maximum.

Inputs:
    EN         - Enables per-cycle trimming of the sample history.
    usageLimit - Maximum number of samples to retain; the buffer holds 128.

Outputs:
    ENO - TRUE when trimming discarded samples or rebuilt the statistics.

InOut:
    None.

Alarms/Faults:
    None. There is no dedicated alarm or fault output.

Assumptions:
    - Call Acc once for each sample to be included in the rolling history.
    - Set usageLimit no greater than the fixed buffer capacity of 128.

Limitations:
    - Only the most recent 128 samples can be retained.
    - Minimum and maximum are recalculated only when a removed sample may
      have invalidated an extremum.

Dependencies:
    - StatisticalAccumulator_REAL.
    - ring_buf and RING_BUF_SIZE.

Example:

    fbTalkBack(EN := TRUE, usageLimit := 32);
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
FUNCTION_BLOCK TalkBack_REAL
VAR_INPUT
	EN         : BOOL;
	usageLimit : RING_BUF_SIZE;
END_VAR
VAR_OUTPUT
	ENO : BOOL;
END_VAR
VAR
	sac   : StatisticalAccumulator_REAL;
	reals : ARRAY[0..127] OF REAL;
	buf   : ring_buf(TO_UDINT(1 + UPPER_BOUND(reals, 1) - LOWER_BOUND(reals, 1)));
END_VAR

(* --- Implementation --- *)
IF EN THEN
	ENO := Cap(usageLimit);
ELSE
	ENO := FALSE;
END_IF
