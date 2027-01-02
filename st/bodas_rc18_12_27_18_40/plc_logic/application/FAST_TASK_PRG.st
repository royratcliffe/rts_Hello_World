(* --- Interface --- *)
(* Reads the system time and attempts to set the high-resolution RTC on
   each execution. The failure counter accumulates unsuccessful attempts
   up to 16#DEAD. The high-resolution RTC uses microsecond resolution
   monotonic time derived from the system clock. *)
{attribute 'analysis' := '-66'}
PROGRAM FAST_TASK_PRG
VAR
	sysTime_fb         : RC4X.SysTime; (* Supplies the current monotonic system time. *)
	sysTime_errCnt_u16 : UINT;         (* Counts cycles where either time update fails; capped at 16#DEAD. *)
END_VAR

(* --- Implementation --- *)
sysTime_fb();
(* The error counter reaches 16#DEAD at 1ms per cycle after
   approximately 570 seconds, or roughly 9.5 minutes. *)
IF NOT (CANNY.SysTimeRtcHighResSet(sysTime_fb.us_u64) AND INF.SysTimeHighResSet(sysTime_fb.us_u64)) THEN
	sysTime_errCnt_u16 := LIMIT(0, sysTime_errCnt_u16 + 1, 16#DEAD);
END_IF;
