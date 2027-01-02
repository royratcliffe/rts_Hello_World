(* --- Interface --- *)
METHOD FB_Init : BOOL
VAR_INPUT
	bInitRetains : BOOL;
	bInCopyCode  : BOOL;
END_VAR

(* --- Implementation --- *)
FB_Init := RC4X.registerCallback(THIS^);
