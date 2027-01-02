(* --- Interface --- *)
{attribute 'analysis' := '-62, -57, -19, -140'}
PROGRAM MAIN_TASK_PRG
VAR
	mode_fb                : INF.Machine;
	udsUUID_fb             : RC4X.UdsUUID;
	saeJ1939Transmitter_fb : SAEJ1939Transmitter;
	saeJ1939Receiver_fb    : SAEJ1939Receiver;
	can1EEC1_fb            : SAEJ1939.EEC(16#F004);
END_VAR
VAR CONSTANT
	modeTopo_as : ARRAY[1..3] OF INF.Tuple := [
		(* top-level modes *)
		(superState := Mode_te.top, subState := Mode_te.init),
		(superState := Mode_te.top, subState := Mode_te.post),
		(superState := Mode_te.top, subState := Mode_te.stop)];
END_VAR
VAR_TEMP
	l : BOOL; (* throw away logic *)
END_VAR

(* --- Implementation --- *)
mode_fb();
IF mode_fb.Depth = 0 THEN
	l := mode_fb.GoTo(Mode_te.init, modeTopo_as);
	ACT_INIT();
	l := mode_fb.GoTo(Mode_te.post, modeTopo_as);
ELSIF mode_fb.ElapsedInState(Mode_te.post) >= ULINT#1_000_000 THEN
	l := mode_fb.GoTo(Mode_te.stop, modeTopo_as);
END_IF;

IF mode_fb.InState(Mode_te.post) THEN
	ACT_POST();
END_IF;

can1EEC1_fb();
l := MAIN_TASK_PRG.TransmitSAEJ1939(minAge_ms_u64 := 100);
saeJ1939Receiver_fb();
