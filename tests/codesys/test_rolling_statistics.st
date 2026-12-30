FUNCTION_BLOCK TestRollingStatistics
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    history : TalkBack_REAL;
END_VAR

(* Insert the middle-valued sample first so trimming removes a non-extreme
   value. The same usage limit must do nothing while disabled, then leave
   [1, 5] and the corresponding statistics when enabled. *)
IF NOT history.Acc(3.0) OR NOT history.Acc(1.0) OR NOT history.Acc(5.0) THEN failures := failures + 1; END_IF;
history(EN := FALSE, usageLimit := 2);
IF history.ENO OR history.Count <> 3 THEN failures := failures + 1; END_IF;
history(EN := TRUE, usageLimit := 2);
IF NOT history.ENO OR history.Count <> 2 OR history.Average <> 3.0
    OR history.Minimum <> 1.0 OR history.Maximum <> 5.0 OR history.Sum <> 6.0
    OR history.Sum2 <> 26.0 OR NOT REPSILONEQ(history.StDev, 2.82842712, 1E-6)
    OR NOT REPSILONEQ(history.StDevP, 2.0, 1E-6) OR NOT REPSILONEQ(history.Variance, 4.0, 1E-6)
    OR NOT REPSILONEQ(history.RMS, 3.60555128, 1E-6) THEN failures := failures + 1; END_IF;
(* Capping again should report no change. Rebuilding from the retained
   samples must preserve their count and sum without consuming history. *)
IF history.Cap(2) OR NOT history.Gen() OR history.Count <> 2 OR history.Sum <> 6.0 THEN
    failures := failures + 1;
END_IF;
history();
IF history.ENO THEN failures := failures + 1; END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
