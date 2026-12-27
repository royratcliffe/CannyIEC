FUNCTION_BLOCK TestScanFilters
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    firstA, firstB : FirstCycle;
    change : DIF;
    integerFilter : LowPass_s32;
    realFilter : PT1;
END_VAR

(* FirstCycle pulses once per instance, not once for the whole test.
   DIF must pulse on both input edges but not on a repeated high input. *)
firstA();
change(IN := TRUE);
IF NOT firstA.Q OR NOT change.Q THEN failures := failures + 1; END_IF;
firstA();
firstB();
change(IN := TRUE);
IF firstA.Q OR NOT firstB.Q OR change.Q THEN failures := failures + 1; END_IF;
change(IN := FALSE);
IF NOT change.Q THEN failures := failures + 1; END_IF;

(* The first valid sample seeds the integer filter but does not publish.
   Invalid samples must not alter the result. Separate signed divisions
   truncate towards zero: -7 - (-7 / 4) + (-3 / 4) gives -6. *)
integerFilter(sample_s32 := -7, update_l := TRUE);
IF integerFilter.filtered_l THEN failures := failures + 1; END_IF;
integerFilter(sample_s32 := 99, update_l := FALSE);
integerFilter(sample_s32 := -3, update_l := TRUE);
IF NOT integerFilter.filtered_l OR integerFilter.filtered_sample_s32 <> -6 THEN
    failures := failures + 1;
END_IF;
integerFilter(sample_s32 := 99, update_l := FALSE);
IF integerFilter.filtered_l OR integerFilter.filtered_sample_s32 <> -6 THEN
    failures := failures + 1;
END_IF;

(* With P between zero and one, PT1 blends input and previous output.
   A negative P must clamp to zero and hold; a P above one must clamp
   to one and pass the input through. *)
realFilter(IN := 8.0, P := 0.25);
IF realFilter.Q <> 2.0 THEN failures := failures + 1; END_IF;
realFilter(IN := 2.0, P := -1.0);
IF realFilter.Q <> 2.0 THEN failures := failures + 1; END_IF;
realFilter(IN := -6.0, P := 0.5);
IF realFilter.Q <> -2.0 THEN failures := failures + 1; END_IF;
realFilter(IN := 16.0, P := 2.0);
IF realFilter.Q <> 16.0 THEN failures := failures + 1; END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
