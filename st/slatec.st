(*
================================================================================
Function Blocks : SLATEC_POLINT and SLATEC_POLYVL

Purpose:
    Calculate the Newton divided-difference coefficients for a set of
    interpolation points, then evaluate the resulting polynomial.

Application:
    Use SLATEC_POLINT to prepare coefficients from paired X and Y samples.
    Pass those coefficients and the original X values to SLATEC_POLYVL to
    evaluate the interpolating polynomial at one or more query points.

Operation:
    1. Set N to the number of sample points, from 1 through 64.
    2. Call SLATEC_POLINT with the sample arrays X and Y. When Valid is TRUE,
       C contains the Newton divided-difference coefficients.
    3. Call SLATEC_POLYVL with the same N, X, and C arrays and the desired
       query value XX. When Valid is TRUE, YY is the polynomial value.

Inputs:
    N      - Number of sample points. Must be between 1 and 64 inclusive.
    X      - Sample abscissae; all values used by SLATEC_POLINT must be
             distinct.
    Y      - Sample ordinates corresponding to X.
    XX     - Abscissa at which SLATEC_POLYVL evaluates the polynomial.

Outputs:
    C      - Newton divided-difference coefficients, indexed from 1 to N.
             Do not use the coefficients when Valid is FALSE.
    YY     - Polynomial value at XX; zero when N is invalid.
    Valid  - For SLATEC_POLINT, TRUE when N is supported and the used X
             values are distinct. For SLATEC_POLYVL, TRUE when N is supported.
             Check this output before using C or YY.

Assumptions:
    - X and Y contain corresponding samples in array elements 1 through N.
    - The X array supplied to SLATEC_POLYVL is unchanged from the one used
      to calculate C.
    - The same N and coefficient array from SLATEC_POLINT are used for each
      evaluation of the interpolating polynomial.

Limitations:
    - The fixed array capacity limits interpolation to 64 points.
    - SLATEC_POLINT requires distinct abscissae; exact equality is used when
      detecting duplicate values.
    - No extrapolation or numerical-conditioning checks are applied.

Example:
    Given X[1..3] = [1.0, 2.0, 3.0] and Y[1..3] = [1.0, 4.0, 9.0],
    execute SLATEC_POLINT with N = 3. Then execute SLATEC_POLYVL with
    XX = 1.5, the same X and N, and the coefficients C from SLATEC_POLINT.
    The resulting YY is 2.25.

Revision History:
    ----------------------------------------------------------------------------
    Date         Version  Author           Description
    ----------------------------------------------------------------------------
    31/10/2026   1.0      Roy Ratcliffe    Initial IEC Structured Text version
    ----------------------------------------------------------------------------

SPDX-License-Identifier: MIT
================================================================================
*)

FUNCTION_BLOCK SLATEC_POLINT
VAR_INPUT
    (* Number of interpolation samples; valid range is 1 through 64 *)
    N : DINT;
    (* Sample abscissae, indexed from 1 through N *)
    X : ARRAY[1..64] OF LREAL;
    (* Sample ordinates corresponding to X *)
    Y : ARRAY[1..64] OF LREAL;
END_VAR
VAR_OUTPUT
    (* Newton divided-difference coefficients, indexed from 1 through N *)
    C : ARRAY[1..64] OF LREAL;
    (* TRUE when N is valid and all used abscissae are distinct *)
    Valid : BOOL;
END_VAR
VAR
    (* Outer coefficient index and inner divided-difference index *)
    K : DINT;
    I : DINT;
    (* Index used to initialise the complete output array *)
    J : DINT;
    (* Difference between the current and preceding sample abscissae *)
    Dif : LREAL;
END_VAR

(* Start with a defined failure status and clear unused coefficient entries. *)
Valid := FALSE;
FOR J := 1 TO 64 DO
    C[J] := LREAL#0.0;
END_FOR;

(* Reject empty input and counts exceeding the fixed array capacity. *)
IF (N >= 1) AND (N <= 64) THEN
    Valid := TRUE;
    (* The first Newton coefficient is the first sample ordinate. *)
    C[1] := Y[1];
    IF N >= 2 THEN
        FOR K := 2 TO N DO
            (* Refine Y[K] into its divided difference against prior samples. *)
            C[K] := Y[K];
            FOR I := 1 TO K - 1 DO
                Dif := X[I] - X[K];
                (* Equal abscissae make the divided difference undefined. *)
                IF Dif = LREAL#0.0 THEN
                    Valid := FALSE;
                    EXIT;
                END_IF;
                C[K] := (C[I] - C[K]) / Dif;
            END_FOR;
            IF NOT Valid THEN
                EXIT;
            END_IF;
        END_FOR;
    END_IF;
END_IF;
END_FUNCTION_BLOCK

FUNCTION_BLOCK SLATEC_POLYVL
VAR_INPUT
    (* Query abscissa at which the interpolating polynomial is evaluated *)
    XX : LREAL;
    (* Number of interpolation samples; valid range is 1 through 64 *)
    N : DINT;
    (* Original sample abscissae used to calculate C *)
    X : ARRAY[1..64] OF LREAL;
    (* Newton divided-difference coefficients from SLATEC_POLINT *)
    C : ARRAY[1..64] OF LREAL;
END_VAR
VAR_OUTPUT
    (* Evaluated polynomial value; zero when N is outside the supported range. *)
    YY : LREAL;
    (* TRUE when N is within the supported range *)
    Valid : BOOL;
END_VAR
VAR
    (* Index of the coefficient and corresponding Newton factor. *)
    K : DINT;
    (* Accumulated product of factors (XX - X[j]) and current polynomial value. *)
    Pione : LREAL;
    Pone : LREAL;
    (* Product and value temporaries for one Newton-form evaluation step. *)
    Pitwo : LREAL;
    Ptwo : LREAL;
END_VAR

(* Define the output even when N is outside the supported range. *)
YY := LREAL#0.0;
Valid := (N >= 1) AND (N <= 64);

IF Valid THEN
    (* Nested multiplication evaluates the Newton-form polynomial. *)
    Pione := LREAL#1.0;
    Pone := C[1];
    IF N = 1 THEN
        YY := Pone;
    ELSE
        FOR K := 2 TO N DO
            (* Extend the Newton basis by (XX - X[K - 1]) and add its term. *)
            Pitwo := (XX - X[K - 1]) * Pione;
            Pione := Pitwo;
            Ptwo := Pone + Pitwo * C[K];
            Pone := Ptwo;
        END_FOR;
        YY := Ptwo;
    END_IF;
END_IF;
END_FUNCTION_BLOCK
