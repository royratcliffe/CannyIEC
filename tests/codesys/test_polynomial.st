FUNCTION_BLOCK TestPolynomial
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    poly : DPOL;
    xs : ARRAY[1..POLDIM] OF LREAL := [0.0, 1.0, 2.0];
    ys : ARRAY[1..POLDIM] OF LREAL := [1.0, 4.0, 9.0];
    coeffs : ARRAY[1..POLDIM] OF LREAL;
    value : LREAL;
    ok : BOOL;
    i : DINT;
END_VAR

(* The points (0, 1), (1, 4) and (2, 9) lie on (x + 1)^2. Check its
   Newton coefficients, extrapolate to x = 3, then verify that using just
   the first point gives a constant polynomial. *)
ok := DPLINT(3, xs, ys, coeffs);
IF NOT ok OR coeffs[1] <> 1.0 OR coeffs[2] <> 3.0 OR coeffs[3] <> 1.0 OR coeffs[4] <> 0.0 THEN
    failures := failures + 1;
END_IF;
ok := DPOLVL(3.0, 3, xs, coeffs, YY => value);
IF NOT ok OR value <> 16.0 THEN failures := failures + 1; END_IF;
ok := DPOLVL(0.5, 1, xs, coeffs, YY => value);
IF NOT ok OR value <> 1.0 THEN failures := failures + 1; END_IF;
(* Check rejection of an oversized evaluation, an empty fit and duplicate
   abscissas. The invalid-size operations must clear their outputs. *)
ok := DPOLVL(0.0, POLDIM + 1, xs, coeffs, YY => value);
IF ok OR value <> 0.0 OR DPLINT(0, xs, ys, coeffs) THEN failures := failures + 1; END_IF;
IF coeffs[1] <> 0.0 OR coeffs[3] <> 0.0 THEN failures := failures + 1; END_IF;
xs[2] := xs[1];
IF DPLINT(2, xs, ys, coeffs) THEN failures := failures + 1; END_IF;

(* The block cannot evaluate before it has samples. A duplicate insert
   must fail without corrupting the fitted polynomial or consuming a slot. *)
poly(EN := TRUE, XX := 3.0);
IF poly.ENO OR NOT poly.Interpolate(0.0, 1.0) OR NOT poly.Interpolate(1.0, 4.0) THEN
    failures := failures + 1;
END_IF;
IF poly.Interpolate(1.0, 99.0) OR NOT poly.Interpolate(2.0, 9.0) THEN failures := failures + 1; END_IF;
poly(EN := TRUE, XX := 3.0);
IF NOT poly.ENO OR poly.YY <> 16.0 THEN failures := failures + 1; END_IF;
ok := poly.POLYVL(0.5, Ordinate => value);
IF NOT ok OR value <> 2.25 THEN failures := failures + 1; END_IF;
(* Fill the remaining slots, reject one extra point, then check that
   disabling suppresses ENO and clearing removes the stored polynomial. *)
FOR i := 3 TO POLDIM - 1 DO
    IF NOT poly.Interpolate(TO_LREAL(i), TO_LREAL((i + 1) * (i + 1))) THEN failures := failures + 1; END_IF;
END_FOR;
IF poly.Interpolate(TO_LREAL(POLDIM), 100.0) THEN failures := failures + 1; END_IF;
poly(EN := FALSE);
IF poly.ENO THEN failures := failures + 1; END_IF;
poly.Clear();
ok := poly.POLYVL(0.0, Ordinate => value);
IF ok OR value <> 0.0 THEN failures := failures + 1; END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
