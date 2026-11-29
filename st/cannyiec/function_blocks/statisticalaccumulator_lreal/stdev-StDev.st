(* --- Interface --- *)
(***********************************************************************
 *                                    StatisticalAccumulator_LREAL.StDev
 ***********************************************************************
 *
 **     Synopsis
 *
 *      StDev : LREAL
 *
 **     Description
 *
 *      The StDev property calculates and returns the standard
 *      deviation of a sample.
 *
 *      StDev assumes that the accumulated data are just a sample of
 *      the whole population.
 *
 **     Return Value
 *
 *      Not-a-number is returned if the accumulator contains less than
 *      two values.
 *
 **********************************************************************)
PROPERTY PUBLIC StDev : LREAL
