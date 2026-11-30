(* --- Interface --- *)
(**     StatisticalAccumulator_LREAL.st -- statistical accumulator
 *
 *      SPDX-License-Identifier: MIT
 *
 **     Description
 *
 *      Instances of the StatisticalAccumulator_LREAL function block
 *      emulate a scientific calculator in statistical mode.  You can
 *      use it to compute the following statistics:
 *
 *              arithmetic mean (average)
 *              standard deviation, sample-based
 *              standard deviation, population-based
 *              root mean square
 *              minimum
 *              maximum
 *
 *      Use the Acc method to add data to the accumulator.  This is
 *      equivalent to the M+ button on a calculator.  The statistics are
 *      updated to reflect the new data value.
 *
 *      All the accumulator's behaviours involve floating-point
 *      operations.  So these instances should not normally be used in
 *      interrupt handlers unless the floating-point unit permits
 *      re-entrancy.  The statistics are maintained incrementally using
 *      Welford's online algorithm, which keeps a running mean and a
 *      running sum of squared differences from the mean.  This is
 *      numerically far more stable in floating-point arithmetic than
 *      accumulating the raw sum of squares, and it keeps the property
 *      reads cheap.  The Sum and Sum2 properties are derived from the
 *      running mean and are therefore approximate.
 *
 *      The algorithm is "online" because it consumes each sample
 *      exactly once, as it arrives, updating the statistics in
 *      constant time and constant memory without retaining the data
 *      series.  That makes it a natural fit for cyclic PLC execution,
 *      where samples stream in scan by scan and storing the whole
 *      series is impractical.
 *
 *      The function block provides the following interface:
 *
 *              Acc(x : LREAL)
 *              Rev(x : LREAL) : BOOL
 *              Clear()
 *              Count : UDINT
 *              Sum : LREAL
 *              Sum2 : LREAL
 *              Average : LREAL
 *              StDev : LREAL
 *              StDevP : LREAL
 *              Variance : LREAL
 *              RMS : LREAL
 *              Minimum : LREAL
 *              Maximum : LREAL
 *
 *      The first three modify the state of an accumulator.  Rev
 *      returns TRUE when the removed value may have invalidated the
 *      minimum or maximum, signalling that the extrema should be
 *      recalculated.  The properties access the statistical information.
 *
 *      Accumulator instances do not throw exceptions.  The quiet
 *      not-a-number constant is returned to indicate an error.
 *
 **     Reference
 *
 *      Welford, B. P. (1962).  "Note on a method for calculating
 *      corrected sums of squares and products".  Technometrics 4 (3),
 *      pp. 419-420.  doi:10.1080/00401706.1962.10490022.  See also
 *      Knuth, D. E., The Art of Computer Programming, volume 2,
 *      Seminumerical Algorithms, section 4.2.2.
 *
 **     Example
 *
 *              VAR
 *                      sac : StatisticalAccumulator_LREAL;
 *              END_VAR
 *
 *              sac.Acc(1.0);
 *              sac.Acc(2.0);
 *              sac.Acc(3.0);
 *              average := sac.Average;
 *              stDev   := sac.StDev;
 *              stDevP  := sac.StDevP;
 *              rms     := sac.RMS;
 *              lo      := sac.Minimum;
 *              hi      := sac.Maximum;
 *
 **********************************************************************)
FUNCTION_BLOCK StatisticalAccumulator_LREAL
VAR
	n    : UDINT; (* n *)
	mean : LREAL; (* running mean of x *)
	m2   : LREAL; (* running sum of squared differences from the mean *)
	lo   : LREAL; (* minimum of x *)
	hi   : LREAL; (* maximum of x *)
END_VAR

(* --- Implementation --- *)
(***********************************************************************
 *      The function block body is empty.  All behaviour is exposed
 *      through the methods and properties above.  There is no
 *      constructor in IEC ST; all variables initialise to zero by
 *      default, matching the state produced by Clear apart from the
 *      not-a-number minimum and maximum, which Minimum and Maximum
 *      guard against when n = 0.
 **********************************************************************)
