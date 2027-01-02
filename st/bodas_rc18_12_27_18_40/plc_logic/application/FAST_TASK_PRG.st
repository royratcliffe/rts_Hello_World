(* --- Interface --- *)
(* Reads the system time and attempts to set the high-resolution RTC on
   each execution. The failure counter accumulates unsuccessful attempts
   up to 16#DEAD. The high-resolution RTC uses microsecond resolution
   monotonic time derived from the system clock. *)
PROGRAM FAST_TASK_PRG
VAR
	sysTime_fb         : RC4X.SysTime; (* Supplies the current monotonic system time. *)
	sysTime_errCnt_u16 : UINT;         (* Counts cycles where either time update fails; capped at 16#DEAD. *)
END_VAR

(* --- Implementation --- *)
sysTime_fb();

IF NOT (CANNY.SysTimeRtcHighResSet(sysTime_fb.us_u64) AND INF.SysTimeHighResSet(sysTime_fb.us_u64)) AND sysTime_errCnt_u16 < 16#DEAD THEN
	sysTime_errCnt_u16 := sysTime_errCnt_u16 + 1;
END_IF;
