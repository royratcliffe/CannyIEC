(* --- Interface --- *)
(*
================================================================================
Function : SysTimeRtcHighResSet

Purpose:
    Store a high-resolution RTC timestamp only when it is later than the
    currently stored timestamp. The timestamp must always advance in time.

Application:
    Capture the high-resolution system time early in each PLC cycle.

Inputs:
    tNow - Candidate high-resolution RTC timestamp.

Return Value:
    BOOL - TRUE if the stored timestamp was updated; FALSE if tNow was
           equal to or earlier than the stored timestamp. In practice,
		   this should never happen. Time runs strictly forward.

Assumptions:
    - The caller supplies tNow from the platform's high-resolution clock.

Limitations:
    - The function does not read BODAS system time itself, which would
      introduce a circular dependency.

Example:
    On BODAS systems, call this function at the beginning of the cycle,
    as follows.

    CANNY.SysTimeRtcHighResSet(bds_sys_getTime());

Revision History:
    ----------------------------------------------------------------------------
    Date         Version  Author           Description
    ----------------------------------------------------------------------------
    04/12/2026   1.0      CannyIEC         Documented existing behaviour
    ----------------------------------------------------------------------------

SPDX-License-Identifier: MIT
================================================================================
*)
FUNCTION SysTimeRtcHighResSet : BOOL
VAR_INPUT
	(* Candidate high-resolution RTC timestamp. *)
	tNow : SYSTIME;
END_VAR

(* --- Implementation --- *)
IF tNow > SysTimeRtcHighRes THEN
	SysTimeRtcHighRes    := tNow;
	SysTimeRtcHighResSet := TRUE;
ELSE
	SysTimeRtcHighResSet := FALSE;
END_IF
