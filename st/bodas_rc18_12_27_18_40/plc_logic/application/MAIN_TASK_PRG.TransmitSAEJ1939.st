(* --- Interface --- *)
METHOD TransmitSAEJ1939 : BOOL
VAR_INPUT
	minAge_ms_u64 : SAEJ1939.MS := 0;
	maxAge_ms_u64 : SAEJ1939.MS := 0;
END_VAR
VAR
	chnl_e : bds_can_Chnl_te;
END_VAR

(* --- Implementation --- *)
FOR chnl_e := bds_can_Chnl_te.BDS_CAN_1_D TO bds_can_Chnl_te.BDS_CAN_4_D DO
	MAIN_TASK_PRG.saeJ1939Transmitter_fb(chnl_e        := chnl_e,
		                                 now_ms_u64    := FAST_TASK_PRG.sysTime_fb.ms_u64,
		                                 minAge_ms_u64 := minAge_ms_u64,
		                                 maxAge_ms_u64 := maxAge_ms_u64);
END_FOR;
