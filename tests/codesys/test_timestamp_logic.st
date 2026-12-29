FUNCTION_BLOCK TestTimestampLogic
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    clockValue : SYSTIME;
    changed, initialised : WAS;
    asym : AsymmetricDebounce;
    sym : SymmetricDebounce;
    key : Button;
    recent, expired : Fluent;
    heartbeat, watchdog : HeartbeatMonitor;
END_VAR

(* Drive the library clock explicitly so the debounce and expiry checks
   are deterministic. Zero means uninitialised; once set, equal or earlier
   timestamps must be rejected and WAS initialisation must succeed. *)
IF SysTimeRtcHighResGet(clockValue) <> ERROR.TIME_OUT OR clockValue <> 0
    OR SysTimeRtcHighResSet(0) OR initialised.FB_Init(FALSE, FALSE) THEN failures := failures + 1; END_IF;
heartbeat(xReceived := TRUE, tExpectedPeriod := 20);
IF NOT heartbeat.xClockError OR heartbeat.xNewSample THEN failures := failures + 1; END_IF;
watchdog(tExpectedPeriod := 20000, tTimeout := 30000);
IF NOT watchdog.xClockError OR watchdog.xTimedOut THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1000) OR SysTimeRtcHighResSet(1000) OR SysTimeRtcHighResSet(999) THEN
    failures := failures + 1;
END_IF;
IF SysTimeRtcHighResGet(clockValue) <> ERROR.NO_ERROR OR clockValue <> 1000 THEN failures := failures + 1; END_IF;
IF NOT initialised.FB_Init(FALSE, FALSE) THEN failures := failures + 1; END_IF;

(* Start a rising edge at timestamp 1000. WAS reports it immediately with
   zero elapsed time, but the debounce outputs and button edges must wait.
   The newly assigned Fluent values both start with age zero. *)
changed(IN := TRUE);
asym(IN := TRUE, tPresetRise := T#20MS, tPresetFall := T#40MS);
sym(IN := TRUE, PT := T#30MS);
key(IN := TRUE);
recent.Fresh(TRUE);
expired.Fresh(FALSE);
IF NOT changed.Q OR changed.ET <> T#0MS OR asym.Q OR sym.Q OR key.Q OR key.xPress OR key.xRelease
    OR recent.KnownSince <> 0 OR expired.KnownSince <> 0 THEN failures := failures + 1; END_IF;

(* At age 19, nothing has reached its debounce delay. A Fluent value
   remains known below its expiry threshold but becomes unknown at equality. *)
IF NOT SysTimeRtcHighResSet(1019) THEN failures := failures + 1; END_IF;
changed();
initialised(IN := FALSE);
asym();
sym();
key();
recent.Stale(20);
expired.Stale(19);
IF changed.Q OR changed.ET <> T#19MS OR initialised.Q OR initialised.ET <> T#19MS OR asym.Q OR sym.Q OR key.Q
    OR recent.KnownSince <> 19 OR expired.KnownSince <> 19
    OR recent.eTrivalent <> Trivalent.holding OR expired.eTrivalent <> Trivalent.unknown THEN
    failures := failures + 1;
END_IF;

(* Advance to the rising thresholds of 20, 30 and 50 ms. Each debouncer
   changes at its own threshold, and the button's press event lasts one call. *)
IF NOT SysTimeRtcHighResSet(1020) THEN failures := failures + 1; END_IF;
asym();
sym();
IF NOT asym.Q OR sym.Q THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1030) THEN failures := failures + 1; END_IF;
sym();
IF NOT sym.Q THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1050) THEN failures := failures + 1; END_IF;
key();
IF NOT key.Q OR NOT key.xPress OR key.xRelease THEN failures := failures + 1; END_IF;
key();
IF NOT key.Q OR key.xPress OR key.xRelease THEN failures := failures + 1; END_IF;
(* Reverse the raw input at timestamp 1050. WAS reports the change and
   resets its age immediately; the debounced outputs must hold for now. *)
asym(IN := FALSE);
sym(IN := FALSE);
changed(IN := FALSE);
key(IN := FALSE);
recent.Fresh(FALSE);
IF NOT asym.Q OR NOT sym.Q OR NOT changed.Q OR changed.ET <> T#0MS OR NOT key.Q
    OR recent.KnownSince <> 0 OR recent.eTrivalent <> Trivalent.notHolding THEN failures := failures + 1; END_IF;

(* Check the falling thresholds in order: 30 ms for the symmetric block,
   40 ms for the asymmetric block and 50 ms for the button. Release must
   pulse for one call without also reporting a press. *)
IF NOT SysTimeRtcHighResSet(1080) THEN failures := failures + 1; END_IF;
asym();
sym();
IF NOT asym.Q OR sym.Q THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1090) THEN failures := failures + 1; END_IF;
asym();
key();
IF asym.Q OR NOT key.Q OR key.xRelease THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1100) THEN failures := failures + 1; END_IF;
key();
IF key.Q OR key.xPress OR NOT key.xRelease THEN failures := failures + 1; END_IF;
key();
IF key.xRelease THEN failures := failures + 1; END_IF;

(* The heartbeat at 1100 ms sets the baseline. The next arrivals are on
   time, 5 ms early and 7 ms late relative to the preceding heartbeat. *)
heartbeat(xReceived := TRUE);
IF heartbeat.xNewSample OR heartbeat.xClockError THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1120) THEN failures := failures + 1; END_IF;
heartbeat(xReceived := TRUE);
IF NOT heartbeat.xNewSample OR heartbeat.tInterval <> 20 OR heartbeat.tJitter <> 0
    OR heartbeat.tLateBy <> 0 THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1135) THEN failures := failures + 1; END_IF;
heartbeat(xReceived := FALSE);
IF heartbeat.xNewSample OR heartbeat.tInterval <> 20 THEN failures := failures + 1; END_IF;
heartbeat(xReceived := TRUE);
IF NOT heartbeat.xNewSample OR heartbeat.tInterval <> 15 OR heartbeat.tJitter <> 5
    OR heartbeat.tLateBy <> 0 THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1162) THEN failures := failures + 1; END_IF;
heartbeat(xReceived := TRUE);
IF NOT heartbeat.xNewSample OR heartbeat.tInterval <> 27 OR heartbeat.tJitter <> 7
    OR heartbeat.tLateBy <> 7 THEN failures := failures + 1; END_IF;

(* A repeated timestamp must not publish a sample or overwrite the last one. *)
heartbeat(xReceived := TRUE);
IF NOT heartbeat.xClockError OR heartbeat.xNewSample OR heartbeat.tInterval <> 27
    OR heartbeat.tJitter <> 7 OR heartbeat.tLateBy <> 7 THEN failures := failures + 1; END_IF;

heartbeat(xReceived := TRUE, xReset := TRUE);
IF heartbeat.xNewSample OR heartbeat.xClockError OR heartbeat.tInterval <> 0
    OR heartbeat.tJitter <> 0 OR heartbeat.tLateBy <> 0 THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1200) THEN failures := failures + 1; END_IF;
heartbeat(xReceived := TRUE, xReset := FALSE);
IF heartbeat.xNewSample THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1222) THEN failures := failures + 1; END_IF;
heartbeat(xReceived := TRUE);
IF NOT heartbeat.xNewSample OR heartbeat.tInterval <> 22 OR heartbeat.tLateBy <> 2 THEN
    failures := failures + 1;
END_IF;
heartbeat(xReceived := TRUE, tExpectedPeriod := 0);
IF NOT heartbeat.xInvalidPeriod OR heartbeat.xNewSample OR heartbeat.tInterval <> 0
    OR heartbeat.tJitter <> 0 OR heartbeat.tLateBy <> 0 THEN failures := failures + 1; END_IF;
(* Start a new series on a microsecond clock with a 20 ms period. *)
IF NOT SysTimeRtcHighResSet(1000000) THEN failures := failures + 1; END_IF;
heartbeat(xReceived := TRUE, tExpectedPeriod := 20000);
IF heartbeat.xInvalidPeriod OR heartbeat.xNewSample THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1020037) THEN failures := failures + 1; END_IF;
heartbeat(xReceived := TRUE);
IF NOT heartbeat.xNewSample OR heartbeat.tInterval <> 20037 OR heartbeat.tJitter <> 37
    OR heartbeat.tLateBy <> 37 OR heartbeat.xTimedOut THEN failures := failures + 1; END_IF;

(* Before the first arrival, expire at 30000 ticks, not one tick earlier. *)
IF NOT SysTimeRtcHighResSet(1030000) THEN failures := failures + 1; END_IF;
watchdog();
IF watchdog.xTimedOut OR watchdog.xClockError THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1059999) THEN failures := failures + 1; END_IF;
watchdog();
IF watchdog.xTimedOut THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1060000) THEN failures := failures + 1; END_IF;
watchdog();
IF NOT watchdog.xTimedOut OR watchdog.xNewSample THEN failures := failures + 1; END_IF;
watchdog(xReceived := TRUE);
IF watchdog.xTimedOut OR watchdog.xNewSample THEN failures := failures + 1; END_IF;

(* A heartbeat on the deadline scan wins; a later gap still produces a sample. *)
IF NOT SysTimeRtcHighResSet(1090000) THEN failures := failures + 1; END_IF;
watchdog(xReceived := TRUE);
IF watchdog.xTimedOut OR NOT watchdog.xNewSample OR watchdog.tInterval <> 30000 THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1120000) THEN failures := failures + 1; END_IF;
watchdog(xReceived := FALSE);
IF NOT watchdog.xTimedOut OR watchdog.xNewSample OR watchdog.tInterval <> 30000 THEN
    failures := failures + 1;
END_IF;
IF NOT SysTimeRtcHighResSet(1130000) THEN failures := failures + 1; END_IF;
watchdog(xReceived := TRUE);
IF watchdog.xTimedOut OR NOT watchdog.xNewSample OR watchdog.tInterval <> 40000
    OR watchdog.tLateBy <> 20000 THEN failures := failures + 1; END_IF;

(* Disabling leaves measurements intact. Re-enabling starts a fresh countdown. *)
IF NOT SysTimeRtcHighResSet(1160000) THEN failures := failures + 1; END_IF;
watchdog(xReceived := FALSE);
IF NOT watchdog.xTimedOut THEN failures := failures + 1; END_IF;
watchdog(tTimeout := 0);
IF watchdog.xTimedOut OR watchdog.tInterval <> 40000 THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1200000) THEN failures := failures + 1; END_IF;
watchdog(tTimeout := 30000);
IF watchdog.xTimedOut THEN failures := failures + 1; END_IF;
IF NOT SysTimeRtcHighResSet(1230000) THEN failures := failures + 1; END_IF;
watchdog();
IF NOT watchdog.xTimedOut THEN failures := failures + 1; END_IF;
watchdog(xReset := TRUE);
IF watchdog.xTimedOut OR watchdog.tInterval <> 0 THEN failures := failures + 1; END_IF;
watchdog(xReset := FALSE);
IF watchdog.xTimedOut THEN failures := failures + 1; END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
