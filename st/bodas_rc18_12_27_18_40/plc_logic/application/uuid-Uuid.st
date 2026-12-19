(* --- Interface --- *)
FUNCTION_BLOCK Uuid
VAR_INPUT
END_VAR
VAR_OUTPUT
	result_u8 : USINT;
END_VAR
VAR
	set_l          : BOOL                  := FALSE;
	uuidAndVer_au8 : ARRAY[0..17] OF USINT := [16#01,
		                                       16#23,
		                                       16#45,
		                                       16#67,
		                                       16#89,
		                                       16#AB,
		                                       16#CD,
		                                       16#EF,
		                                       16#01,
		                                       16#23,
		                                       16#45,
		                                       16#67,
		                                       16#89,
		                                       16#AB,
		                                       16#CD,
		                                       16#EF,
		                                       16#00,
		                                       16#01];
END_VAR

(* --- Implementation --- *)
(* bds_uds_setUUID sets the UUID used for ODX identification through UDS
   data identifier 16#F19E. The API accepts a pointer to the bytes and a
   length of up to 18 bytes; call it once during application setup, from
   a trusted partition. Check result_u8: 16#00 means success; 16#01
   means the pointer is invalid. The byte values above are
   examples—replace them with your assigned UUID data. *)
IF NOT set_l THEN
	result_u8 := bds_uds_setUUID(ADR(uuidAndVer_au8[LOWER_BOUND(uuidAndVer_au8, 1)]), 18);
	set_l     := TRUE;
END_IF
