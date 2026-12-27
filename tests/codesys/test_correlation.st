FUNCTION_BLOCK TestCorrelation
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    xs : ARRAY[-1..1] OF LREAL := [3.0, 0.0, 4.0];
    ys : ARRAY[0..1] OF LREAL := [4.0, 3.0];
    sums : ARRAY[-3..2] OF LREAL;
    ok : BOOL;
    i : DINT;
END_VAR

(* For each lag, sum xs[i + lag] * ys[i] over the overlapping indices
   of the two arrays, skipping pairs containing NaN. The outer lags
   have no overlap, so their results must be NaN rather than zero. *)
xs[0] := FPU.GetLRealSpecialVal(FPU.ESpecial_FP_Value.NaN);
ok := CrossCorrelate(xs, ys, sums);
IF NOT ok OR sums[-2] <> 9.0 OR sums[-1] <> 12.0 OR sums[0] <> 12.0 OR sums[1] <> 16.0
    OR NOT FPU.IsLRealNaN(sums[-3]) OR NOT FPU.IsLRealNaN(sums[2]) THEN
    failures := failures + 1;
END_IF;

(* Both inputs have energy 3^2 + 4^2 = 25 after excluding the NaN sample.
   Unit-energy normalisation divides the finite sums by 25. *)
ok := CrossCorrelateUnitEnergy(xs, ys, sums);
IF NOT ok OR NOT LREPSILONEQ(sums[-2], 0.36, 1E-12) OR NOT LREPSILONEQ(sums[-1], 0.48, 1E-12)
    OR NOT LREPSILONEQ(sums[0], 0.48, 1E-12) OR NOT LREPSILONEQ(sums[1], 0.64, 1E-12)
    OR NOT FPU.IsLRealNaN(sums[2]) THEN failures := failures + 1; END_IF;
(* A zero-energy input cannot be normalised. The call still succeeds but
   every lag, including those with overlap, must be reported as NaN. *)
ys[0] := 0.0;
ys[1] := 0.0;
ok := CrossCorrelateUnitEnergy(xs, ys, sums);
IF NOT ok THEN failures := failures + 1; END_IF;
FOR i := LOWER_BOUND(sums, 1) TO UPPER_BOUND(sums, 1) DO
    IF NOT FPU.IsLRealNaN(sums[i]) THEN failures := failures + 1; END_IF;
END_FOR;
finished := TRUE;
END_FUNCTION_BLOCK
