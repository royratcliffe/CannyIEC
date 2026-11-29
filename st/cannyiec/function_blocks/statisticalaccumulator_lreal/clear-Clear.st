(* --- Interface --- *)
(***********************************************************************
 *                                    StatisticalAccumulator_LREAL.Clear
 ***********************************************************************
 *
 **     Synopsis
 *
 *      Clear()
 *
 **     Description
 *
 *      The Clear operation resets the statistical accumulator.  The
 *      number of data values is cleared to zero.
 *
 **********************************************************************)
METHOD PUBLIC Clear

(* --- Implementation --- *)
n    := 0;
mean := 0.0;
m2   := 0.0;
lo   := NaN;
hi   := NaN;
