FUNCTION_BLOCK TestByteConversion
VAR_OUTPUT
    failures : INT;
    finished : BOOL;
END_VAR
VAR
    data : ARRAY[-2..0] OF USINT := [16#11, 16#22, 16#33];
END_VAR

(* Put the low and high bytes at opposite ends of an array with negative
   indices. The untouched middle byte detects a write to the wrong slot. *)
IF NOT U16_TO_AU8(i32Lo := 0, i32Hi := -2, u16 := 16#12AB, au8 := data)
    OR data[0] <> 16#AB OR data[-2] <> 16#12 OR data[-1] <> 16#22 THEN
    failures := failures + 1;
END_IF;
(* Round-trip the value, then swap the indices to verify that the supplied
   index roles, not their numeric order, determine the byte order. *)
IF AU8_TO_U16(i32Lo := 0, i32Hi := -2, u16XX := 0, au8 := data) <> 16#12AB
    OR AU8_TO_U16(i32Lo := -2, i32Hi := 0, u16XX := 0, au8 := data) <> 16#AB12 THEN
    failures := failures + 1;
END_IF;
(* Try both sides of the array bounds for each index independently. An
   invalid write must return FALSE without modifying even the valid slot. *)
IF U16_TO_AU8(i32Lo := -3, i32Hi := -2, u16 := 16#FFFF, au8 := data)
    OR U16_TO_AU8(i32Lo := 1, i32Hi := -2, u16 := 16#FFFF, au8 := data)
    OR U16_TO_AU8(i32Lo := 0, i32Hi := -3, u16 := 16#FFFF, au8 := data)
    OR U16_TO_AU8(i32Lo := 0, i32Hi := 1, u16 := 16#FFFF, au8 := data)
    OR data[0] <> 16#AB OR data[-2] <> 16#12 OR data[-1] <> 16#22 THEN
    failures := failures + 1;
END_IF;
(* The matching invalid reads must return the entire caller-supplied
   fallback, not a value assembled from just the valid byte. *)
IF AU8_TO_U16(i32Lo := -3, i32Hi := 0, u16XX := 16#A55A, au8 := data) <> 16#A55A
    OR AU8_TO_U16(i32Lo := 1, i32Hi := 0, u16XX := 16#A55A, au8 := data) <> 16#A55A
    OR AU8_TO_U16(i32Lo := -2, i32Hi := -3, u16XX := 16#A55A, au8 := data) <> 16#A55A
    OR AU8_TO_U16(i32Lo := -2, i32Hi := 1, u16XX := 16#A55A, au8 := data) <> 16#A55A THEN
    failures := failures + 1;
END_IF;
finished := TRUE;
END_FUNCTION_BLOCK
