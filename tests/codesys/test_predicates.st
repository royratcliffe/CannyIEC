FUNCTION_BLOCK TestPredicates
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    state : Trivalent;
END_VAR

(* Exercise the signed integer endpoints and REAL inputs on either side
   of zero. Positive values and zero must not report a negative sign. *)
IF NOT ISIGNBIT(INT#-32768) OR ISIGNBIT(0) OR ISIGNBIT(INT#32767)
    OR NOT RSIGNBIT(-0.125) OR RSIGNBIT(0.0) OR RSIGNBIT(0.125) THEN
    failures := failures + 1;
END_IF;
(* An exact difference of 0.25 is within a tolerance of 0.25 but outside
   0.125. Use both operand orders and precisions to exercise the boundary. *)
IF NOT REPSILONEQ(1.0, 1.25, 0.25) OR REPSILONEQ(1.25, 1.0, 0.125)
    OR NOT LREPSILONEQ(1.25, 1.0, 0.25) OR LREPSILONEQ(1.0, 1.25, 0.125) THEN
    failures := failures + 1;
END_IF;
(* Unknown is not the same as known false: the states must remain
   distinguishable through the Known and Holding predicates. *)
state := Trivalent.unknown;
IF IsTrivalentKnown(state) OR IsTrivalentHolding(state) THEN failures := failures + 1; END_IF;
state := Trivalent.notHolding;
IF NOT IsTrivalentKnown(state) OR IsTrivalentHolding(state) THEN failures := failures + 1; END_IF;
state := Trivalent.holding;
IF NOT IsTrivalentKnown(state) OR NOT IsTrivalentHolding(state) THEN failures := failures + 1; END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
