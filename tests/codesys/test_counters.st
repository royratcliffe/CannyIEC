FUNCTION_BLOCK TestCounters
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    countUp : CTUR_TRIG;
    countDown : CTDR_TRIG;
END_VAR

(* Call the counters repeatedly within one fixture scan to model a sequence
   of input edges. Reset starts the up-counter at zero; load starts the
   down-counter at its preset. Neither operation should emit a pulse. *)
countUp(CU := FALSE, RESET := TRUE, PV := 2);
countDown(CD := FALSE, LOAD := TRUE, PV := 2);
IF countUp.Q OR countUp.CV <> 0 OR countDown.Q OR countDown.CV <> 2 THEN
    failures := failures + 1;
END_IF;
(* The first rising edge moves both counters to one without reaching their
   respective limits. Holding the inputs high must not count again. *)
countUp(CU := TRUE, RESET := FALSE);
countDown(CD := TRUE, LOAD := FALSE);
IF countUp.Q OR countUp.CV <> 1 OR countDown.Q OR countDown.CV <> 1 THEN
    failures := failures + 1;
END_IF;
countUp(CU := TRUE);
countDown(CD := TRUE);
IF countUp.Q OR countUp.CV <> 1 OR countDown.Q OR countDown.CV <> 1 THEN
    failures := failures + 1;
END_IF;
(* A low input re-arms edge detection. The next rising edge reaches the
   preset for the up-counter and zero for the down-counter. Both Q outputs
   must pulse on that call only, even though both values stay at their limits. *)
countUp(CU := FALSE);
countDown(CD := FALSE);
countUp(CU := TRUE);
countDown(CD := TRUE);
IF NOT countUp.Q OR countUp.CV <> 2 OR NOT countDown.Q OR countDown.CV <> 0 THEN
    failures := failures + 1;
END_IF;
countUp(CU := TRUE);
countDown(CD := TRUE);
IF countUp.Q OR countUp.CV <> 2 OR countDown.Q OR countDown.CV <> 0 THEN
    failures := failures + 1;
END_IF;

(* Reset and reload with a preset of one. A single fresh edge must now
   reach each limit and emit another pulse. *)
countUp(CU := FALSE, RESET := TRUE, PV := 1);
countDown(CD := FALSE, LOAD := TRUE, PV := 1);
IF countUp.Q OR countUp.CV <> 0 OR countDown.Q OR countDown.CV <> 1 THEN
    failures := failures + 1;
END_IF;
countUp(CU := TRUE, RESET := FALSE);
countDown(CD := TRUE, LOAD := FALSE);
IF NOT countUp.Q OR countUp.CV <> 1 OR NOT countDown.Q OR countDown.CV <> 0 THEN
    failures := failures + 1;
END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
