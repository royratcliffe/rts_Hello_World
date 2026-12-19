(* --- Interface --- *)
METHOD SetVersion
VAR_INPUT
	major_u8 : USINT;
	minor_u8 : USINT;
END_VAR

(* --- Implementation --- *)
uuidAndVer_au8[LOWER_BOUND(uuidAndVer_au8, 1) + 16] := major_u8;
uuidAndVer_au8[LOWER_BOUND(uuidAndVer_au8, 1) + 17] := minor_u8;
