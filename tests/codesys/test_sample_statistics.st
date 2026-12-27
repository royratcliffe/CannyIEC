FUNCTION_BLOCK TestSampleStatistics
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    single : StatisticalAccumulator_REAL;
    lr : StatisticalAccumulator_LREAL;
END_VAR

(* Check both precisions from empty. There is no sample to reverse, and
   statistics that need at least one sample must be NaN. *)
single.Clear();
lr.Clear();
IF single.Count <> 0 OR lr.Count <> 0 OR single.Rev(1.0) OR lr.Rev(1.0)
    OR NOT FPU.IsRealNaN(single.Average) OR NOT FPU.IsLRealNaN(lr.Average)
    OR NOT FPU.IsRealNaN(single.RMS) OR NOT FPU.IsLRealNaN(lr.RMS) THEN failures := failures + 1; END_IF;

(* With a single sample, population deviation is zero but sample
   deviation is undefined. Then compare both implementations against
   known results for [1, 3, 5], using tolerances appropriate to each type. *)
single.Acc(1.0);
lr.Acc(1.0);
IF NOT FPU.IsRealNaN(single.StDev) OR NOT FPU.IsLRealNaN(lr.StDev)
    OR single.StDevP <> 0.0 OR lr.StDevP <> 0.0 THEN failures := failures + 1; END_IF;
single.Acc(3.0);
single.Acc(5.0);
lr.Acc(3.0);
lr.Acc(5.0);
IF single.Count <> 3 OR single.Average <> 3.0 OR single.Minimum <> 1.0 OR single.Maximum <> 5.0
    OR single.Sum <> 9.0 OR single.Sum2 <> 35.0 OR NOT REPSILONEQ(single.StDev, 2.0, 1E-6)
    OR NOT REPSILONEQ(single.StDevP, 1.63299316, 1E-6)
    OR NOT REPSILONEQ(single.Variance, 2.66666667, 1E-6)
    OR NOT REPSILONEQ(single.RMS, 3.41565026, 1E-6) THEN failures := failures + 1; END_IF;
IF lr.Count <> 3 OR lr.Average <> 3.0 OR lr.Minimum <> 1.0 OR lr.Maximum <> 5.0
    OR lr.Sum <> 9.0 OR lr.Sum2 <> 35.0 OR NOT LREPSILONEQ(lr.StDev, 2.0, 1E-12)
    OR NOT LREPSILONEQ(lr.StDevP, LREAL#1.63299316185545, 1E-12)
    OR NOT LREPSILONEQ(lr.Variance, LREAL#2.66666666666667, 1E-12)
    OR NOT LREPSILONEQ(lr.RMS, LREAL#3.41565025531987, 1E-12) THEN failures := failures + 1; END_IF;

(* Reversing 3 leaves the extrema unchanged and does not request a
   refresh. Reversing 1 may invalidate the minimum, so it must request
   a refresh while still updating the mean to the only remaining value. *)
IF single.Rev(3.0) OR lr.Rev(3.0) OR single.Count <> 2 OR lr.Count <> 2
    OR single.Sum <> 6.0 OR lr.Sum <> 6.0 OR single.Sum2 <> 26.0 OR lr.Sum2 <> 26.0 THEN
    failures := failures + 1;
END_IF;
IF NOT single.Rev(1.0) OR NOT lr.Rev(1.0) OR single.Average <> 5.0 OR lr.Average <> 5.0 THEN
    failures := failures + 1;
END_IF;
(* Clearing a populated accumulator restores the empty-state results. *)
single.Clear();
lr.Clear();
IF single.Count <> 0 OR lr.Count <> 0 OR single.Sum2 <> 0.0 OR lr.Sum2 <> 0.0
    OR NOT FPU.IsRealNaN(single.Minimum) OR NOT FPU.IsLRealNaN(lr.Maximum) THEN failures := failures + 1; END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
