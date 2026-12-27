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
END_VAR

(* Drive the library clock explicitly so the debounce and expiry checks
   are deterministic. Zero means uninitialised; once set, equal or earlier
   timestamps must be rejected and WAS initialisation must succeed. *)
IF SysTimeRtcHighResGet(clockValue) <> ERROR.TIME_OUT OR clockValue <> 0
    OR SysTimeRtcHighResSet(0) OR initialised.FB_Init(FALSE, FALSE) THEN failures := failures + 1; END_IF;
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
finished := TRUE;
END_FUNCTION_BLOCK
