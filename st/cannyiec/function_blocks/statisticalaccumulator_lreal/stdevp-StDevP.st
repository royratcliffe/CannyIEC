(* --- Interface --- *)
(***********************************************************************
 *                                   StatisticalAccumulator_LREAL.StDevP
 ***********************************************************************
 *
 **     Synopsis
 *
 *      StDevP : LREAL
 *
 **     Description
 *
 *      The StDevP property calculates the standard deviation of an
 *      entire population.
 *
 *      StDevP assumes that the accumulated data are the entire
 *      population, not just a sample.
 *
 **     Return Value
 *
 *      Not-a-number is returned if the accumulator is empty.
 *
 **********************************************************************)
PROPERTY PUBLIC StDevP : LREAL
