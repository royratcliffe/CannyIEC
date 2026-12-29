(* --- Interface --- *)
(*
Function Block : HeartbeatMonitor

Purpose:
    Compare the interval between received heartbeats with the expected period.

Clock:
    Update the library clock with SysTimeRtcHighResSet before processing a
    heartbeat. With timeout monitoring enabled, update it every scan, even
    without an arrival. The period, timeout and measurements all use the RTC
    timestamp unit.

Operation:
    Call cyclically with xReceived TRUE only for a new arrival. The input is
    not edge-triggered: consecutive TRUE calls represent distinct arrivals.
    The first valid arrival sets the baseline without producing a sample.
    Later arrivals publish an interval, jitter and lateness. Use xNewSample
    to tell when these measurements have been updated.

    An unset clock or a timestamp no later than the previous accepted one
    rejects the arrival and leaves the baseline and last sample unchanged.
    Calls without an arrival retain the measurements. Reset or a zero period
    clears both the measurements and the baseline and ignores any arrival on
    that call.

Timeout:
    A non-zero tTimeout starts monitoring on the first call with a usable
    clock, even before the first heartbeat. xTimedOut is TRUE once the
    elapsed time reaches tTimeout. A valid heartbeat clears it and restarts
    the countdown, including a heartbeat received on the deadline scan.
    Reset, a zero period or a zero timeout clears and disarms the countdown.
    If the clock is unset or earlier than either timing baseline, xClockError
    is TRUE and an armed timeout retains its last state.

Limitations:
    The block measures when the PLC processes arrivals, not network latency.
    A timeout does not discard the previous arrival: the next sample includes
    the full gap. The timeout cannot advance if the RTC stops updating.

Example:
    With a microsecond clock, a 100 ms heartbeat and a 300 ms timeout:

    fbHeartbeat(xReceived := xNewHeartbeat, tExpectedPeriod := 100000,
                tTimeout := 300000);

    An interval of 100037 gives 37 microseconds of jitter and lateness.
*)
FUNCTION_BLOCK HeartbeatMonitor
VAR_INPUT
	xReceived       : BOOL;    (* One new heartbeat on this call. *)
	tExpectedPeriod : SYSTIME; (* Non-zero period in RTC timestamp units. *)
	xReset          : BOOL;    (* Clear measurements and the previous arrival. *)
	tTimeout        : SYSTIME; (* Timeout in RTC timestamp units; zero disables it. *)
END_VAR
VAR_OUTPUT
	xNewSample     : BOOL;    (* TRUE on the call that publishes a new sample. *)
	tInterval      : SYSTIME; (* Time since the previous accepted arrival. *)
	tJitter        : SYSTIME; (* Absolute deviation from the expected period. *)
	tLateBy        : SYSTIME; (* Amount over the expected period; zero if on time or early. *)
	xInvalidPeriod : BOOL;    (* TRUE while the expected period is zero. *)
	xClockError    : BOOL;    (* TRUE on a call that encounters an unusable timestamp. *)
	xTimedOut      : BOOL;    (* TRUE while the elapsed time is at least tTimeout. *)
END_VAR
VAR
	tPreviousArrival : SYSTIME;
	tTimeoutStart    : SYSTIME;
END_VAR
VAR_TEMP
	xPeriodInvalid    : BOOL;
	xValidArrival     : BOOL;
	tNow              : SYSTIME;
	tMeasuredInterval : SYSTIME;
	tDeviation        : SYSTIME;
END_VAR

(* --- Implementation --- *)
(* Clear the per-call flags without discarding the last measurement. *)
xPeriodInvalid := tExpectedPeriod = 0;
xNewSample     := FALSE;
xClockError    := FALSE;
xInvalidPeriod := xPeriodInvalid;
IF xReset OR xPeriodInvalid THEN
	tPreviousArrival := 0;
	tTimeoutStart    := 0;
	tInterval        := 0;
	tJitter          := 0;
	tLateBy          := 0;
	xTimedOut        := FALSE;
	RETURN;
END_IF;

(* Disabling the watchdog does not disable arrival measurements. *)
IF tTimeout = 0 THEN
	tTimeoutStart := 0;
	xTimedOut     := FALSE;
	IF NOT xReceived THEN
		RETURN;
	END_IF;
END_IF;

(* Reject unusable timestamps before subtracting unsigned clock values. *)
IF SysTimeRtcHighResGet(tNow) <> ERROR.NO_ERROR OR tNow < tPreviousArrival OR tNow < tTimeoutStart THEN
	xClockError := TRUE;
	RETURN;
END_IF;

(* An unchanged timestamp is valid on an idle scan, but not for a new arrival. *)
xValidArrival := xReceived AND (tNow <> tPreviousArrival);
xClockError   := xReceived AND NOT xValidArrival;
IF xValidArrival THEN
	(* The first arrival only establishes a baseline. *)
	IF tPreviousArrival <> 0 THEN
		tMeasuredInterval := tNow - tPreviousArrival;
		IF tMeasuredInterval >= tExpectedPeriod THEN
			tDeviation := tMeasuredInterval - tExpectedPeriod;
			tLateBy    := tDeviation;
		ELSE
			tDeviation := tExpectedPeriod - tMeasuredInterval;
			tLateBy    := 0;
		END_IF;

		tInterval  := tMeasuredInterval;
		tJitter    := tDeviation;
		xNewSample := TRUE;
	END_IF;

	tPreviousArrival := tNow;
END_IF;

(* Arm before the first arrival and restart on a valid arrival before checking
   expiry, so an arrival on the deadline takes precedence. *)
IF tTimeout <> 0 THEN
	IF tTimeoutStart = 0 OR xValidArrival THEN
		tTimeoutStart := tNow;
	END_IF;

	xTimedOut := tNow - tTimeoutStart >= tTimeout;
END_IF;
