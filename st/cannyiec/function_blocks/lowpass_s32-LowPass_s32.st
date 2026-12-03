(* --- Interface --- *)
{attribute 'analysis' := '-57'}
FUNCTION_BLOCK LowPass_s32
VAR_INPUT
	sample_s32 : DINT; (* Current input sample. *)
	update_l   : BOOL; (* Update the filter only when the sample is valid. *)
END_VAR
VAR_OUTPUT
	filtered_l          : BOOL; (* TRUE when a new filtered value is produced. *)
	filtered_sample_s32 : DINT; (* Holds its last value when update_l is FALSE or while seeding. *)
END_VAR
VAR
	initialised_l : BOOL := FALSE;
	filtered_s32  : DINT;
END_VAR

(* --- Implementation --- *)
(* Seed from the first valid sample; thereafter:

   Previous filtered sample --[ x 3/4 ]----|
                                           +--> New filtered sample
   Input sample --------------[ x 1/4 ]----|

   Integer division truncates, as in the original implementation. For example,
   1000 and 2000 produce 1250. *)
filtered_l := FALSE;
IF update_l THEN
	IF NOT initialised_l THEN
		(* Seed the internal accumulator; do not publish a filtered output yet. *)
		filtered_s32  := sample_s32;
		initialised_l := TRUE;
	ELSE
		(* Apply the 3/4 + 1/4 step. Keep the divisions separate to preserve
		   the original integer-truncation behaviour, including for negatives. *)
		filtered_s32        := filtered_s32 - (filtered_s32 / DINT#4) + (sample_s32 / DINT#4);
		filtered_sample_s32 := filtered_s32;
		filtered_l          := TRUE;
	END_IF;
END_IF;
