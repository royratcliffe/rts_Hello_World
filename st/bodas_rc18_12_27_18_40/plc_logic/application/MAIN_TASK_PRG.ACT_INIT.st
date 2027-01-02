(* --- Implementation --- *)
l := TRUE;
l := l AND bds_xcp_setMode(BDS_ENABLE_XCP_DU16);
l := l AND can1EEC1_fb.Tx(1);
udsUUID_fb.SetVer(1, 1);
