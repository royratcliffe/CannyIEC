FUNCTION_BLOCK TestRuntimeTimers
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    clock : CLK;
    controller : BangBangControllerWithTimeHysteresis;
    clockStep, controlStep : INT;
    clockSince, controlSince, now : TIME;
END_VAR

(* Run both state machines on the same simulator clock. Check minimum
   elapsed times, not exact scan counts, so scheduling can vary. *)
now := TIME();
CASE clockStep OF
    (* Measure the first rise from the initial disabled call (at least
       50 ms with PTHI set to 50 ms). Then measure the high phase from
       rise to fall (at least 80 ms with PTLO set to 80 ms). *)
    0:
        clock(EN := FALSE, PTHI := T#50MS, PTLO := T#80MS);
        IF clock.Q THEN failures := failures + 1; END_IF;
        clockSince := now;
        clockStep := 1;
    1:
        clock(EN := TRUE);
        IF clock.Q THEN
            IF now - clockSince < T#50MS THEN failures := failures + 1; END_IF;
            clockSince := now;
            clockStep := 2;
        END_IF;
    2:
        clock(EN := TRUE);
        IF NOT clock.Q THEN
            IF now - clockSince < T#80MS THEN failures := failures + 1; END_IF;
            clockStep := 3;
        END_IF;
    (* Disable the clock after it goes high again. Observe it for longer
       than PTLO to check that a disabled instance holds its output. *)
    3:
        clock(EN := TRUE);
        IF clock.Q THEN
            clockSince := now;
            clockStep := 4;
        END_IF;
    4:
        clock(EN := FALSE);
        IF NOT clock.Q THEN failures := failures + 1; END_IF;
        IF now - clockSince >= T#100MS THEN clockStep := 5; END_IF;
END_CASE;

(* Use 9.0 to request on and the exact separation value 10.0 to request
   off. The output must observe the independent 60 ms and 90 ms delays. *)
CASE controlStep OF
    0:
        controller(xEnable := FALSE, rInputValue := 9.0, rSeparationValue := 10.0,
            tHysteresisTimeToOn := T#60MS, tHysteresisTimeToOff := T#90MS);
        IF controller.xBusy OR controller.xOutput THEN failures := failures + 1; END_IF;
        controlStep := 1;
    1:
        controller(xEnable := TRUE);
        IF NOT controller.xBusy OR controller.xOutput THEN failures := failures + 1; END_IF;
        controlSince := now;
        controlStep := 2;
    2:
        controller();
        IF controller.xOutput THEN
            IF now - controlSince < T#60MS THEN failures := failures + 1; END_IF;
            controlSince := now;
            controlStep := 3;
        END_IF;
    3:
        controller(rInputValue := 10.0);
        IF NOT controller.xOutput THEN
            IF now - controlSince < T#90MS THEN failures := failures + 1; END_IF;
            controlStep := 4;
        END_IF;
    (* Turn the output back on, then disable it while high. Re-enabling
       must restart busy but low rather than retaining the old output. *)
    4:
        controller(rInputValue := 9.0);
        IF controller.xOutput THEN controlStep := 5; END_IF;
    5:
        controller(xEnable := FALSE);
        IF controller.xOutput OR controller.xBusy THEN failures := failures + 1; END_IF;
        controlStep := 6;
    6:
        controller(xEnable := TRUE);
        IF controller.xOutput OR NOT controller.xBusy THEN failures := failures + 1; END_IF;
        controlStep := 7;
END_CASE;
IF controller.xError OR controller.eErrorID <> 0 THEN failures := failures + 1; END_IF;

finished := clockStep = 5 AND controlStep = 7;
END_FUNCTION_BLOCK
