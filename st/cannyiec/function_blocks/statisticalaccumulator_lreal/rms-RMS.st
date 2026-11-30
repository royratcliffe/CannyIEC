(* --- Interface --- *)
(***********************************************************************
 *                                      StatisticalAccumulator_LREAL.RMS
 ***********************************************************************
 *
 **     Synopsis
 *
 *      RMS : LREAL
 *
 **     Description
 *
 *      The RMS property returns the root mean square of the
 *      accumulated data.
 *
 *      Squaring each value prevents positive and negative values from
 *      cancelling.  For zero-mean data, RMS equals StDevP; any DC
 *      offset is included in the RMS.
 *
 **     Return Value
 *
 *      Not-a-number is returned if the accumulator is empty.
 *
 ***********************************************************************)
PROPERTY PUBLIC RMS : LREAL
