(* --- Interface --- *)
(***********************************************************************
 *                                      StatisticalAccumulator_LREAL.NaN
 ***********************************************************************
 *
 **     Synopsis
 *
 *      NaN : LREAL
 *
 **     Description
 *
 *      The NaN property returns the quiet not-a-number constant.  IEC
 *      ST has no not-a-number literal, so reinterpret the IEEE 754
 *      quiet not-a-number bit pattern as an LREAL.
 *
 **********************************************************************)
PROPERTY PRIVATE NaN : LREAL
