FUNCTION_BLOCK TestLowPass
VAR_OUTPUT
    failures : INT;
END_VAR
VAR
    filter : LowPass_s32;
    negativeFilter : LowPass_s32;
END_VAR

(* An invalid sample neither seeds nor updates the filter. *)
filter(sample_s32 := 4000, update_l := FALSE);
IF filter.filtered_l THEN failures := failures + 1; END_IF;
filter(sample_s32 := 1000, update_l := TRUE);
IF filter.filtered_l THEN failures := failures + 1; END_IF;
filter(sample_s32 := 2000, update_l := TRUE);
IF NOT filter.filtered_l OR filter.filtered_sample_s32 <> 1250 THEN
    failures := failures + 1;
END_IF;
filter(sample_s32 := 4000, update_l := FALSE);
IF filter.filtered_l OR filter.filtered_sample_s32 <> 1250 THEN
    failures := failures + 1;
END_IF;
filter(sample_s32 := 0, update_l := TRUE);
IF NOT filter.filtered_l OR filter.filtered_sample_s32 <> 938 THEN
    failures := failures + 1;
END_IF;

(* Separate divisions truncate towards zero for negative samples too. *)
negativeFilter(sample_s32 := -7, update_l := TRUE);
negativeFilter(sample_s32 := -3, update_l := TRUE);
IF NOT negativeFilter.filtered_l OR negativeFilter.filtered_sample_s32 <> -6 THEN
    failures := failures + 1;
END_IF;
END_FUNCTION_BLOCK
