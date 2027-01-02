(* --- Interface --- *)
{attribute 'qualified_only'}
{attribute 'strict'}
TYPE Mode_te : (
		top := INF.EMPTY_STATE, (* infinity; the top-level outer state *)
		init,                   (* first-cycle initialisation *)
		post,                   (* power-on self-test; lasts for 1s *)
		operational,            (* fully operational *)
		test,                   (* test mode *)
		stop                    (* emergency stop *)
	) UINT;
END_TYPE
