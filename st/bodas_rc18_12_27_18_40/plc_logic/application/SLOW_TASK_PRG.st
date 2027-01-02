(* --- Interface --- *)
PROGRAM SLOW_TASK_PRG
VAR
END_VAR
VAR_TEMP
	l : BOOL;
END_VAR

(* --- Implementation --- *)
l := MAIN_TASK_PRG.TransmitSAEJ1939(minAge_ms_u64 := 100);
