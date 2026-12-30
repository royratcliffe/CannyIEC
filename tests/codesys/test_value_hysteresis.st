FUNCTION_BLOCK TestValueHysteresis
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    controller : BangBangControllerWithValueHysteresis;
END_VAR

(* The lower threshold is strict: equality leaves the output off, and
   falling below it turns the output on. No error should be reported. *)
controller(xEnable := TRUE, rInputValue := 10.0,
    rHysteresisValueToOn := 10.0, rHysteresisValueToOff := 20.0);
IF NOT controller.xBusy OR controller.xOutput OR controller.xError
    OR controller.eErrorID <> 0 THEN
    failures := failures + 1;
END_IF;
controller(rInputValue := 9.0);
IF NOT controller.xOutput THEN failures := failures + 1; END_IF;
(* The band retains the previous state. Check that the upper threshold
   also requires a strict crossing, then return to the same in-band value
   to show that it now holds the output off. *)
controller(rInputValue := 15.0);
IF NOT controller.xOutput THEN failures := failures + 1; END_IF;
controller(rInputValue := 20.0);
IF NOT controller.xOutput THEN failures := failures + 1; END_IF;
controller(rInputValue := 21.0);
IF controller.xOutput THEN failures := failures + 1; END_IF;
controller(rInputValue := 15.0);
IF controller.xOutput THEN failures := failures + 1; END_IF;
(* Latch the output on again, then disable while the input still requests
   on. Re-enabling inside the band must not restore the old latch state. *)
controller(rInputValue := 9.0);
controller(xEnable := FALSE);
IF controller.xBusy OR controller.xOutput OR controller.xError
    OR controller.eErrorID <> 0 THEN
    failures := failures + 1;
END_IF;
controller(xEnable := TRUE, rInputValue := 15.0);
IF NOT controller.xBusy OR controller.xOutput THEN failures := failures + 1; END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
