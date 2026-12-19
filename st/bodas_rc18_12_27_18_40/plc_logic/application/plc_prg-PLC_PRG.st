(* --- Interface --- *)
PROGRAM PLC_PRG
VAR
	data_au8 : ARRAY[0..7] OF USINT;
	err_u16  : UINT;
END_VAR
VAR
	Uuid_fb : Uuid;
END_VAR

(* --- Implementation --- *)
Uuid_fb.SetVersion(1, 1);
Uuid_fb();
err_u16 := bds_can_sendData(bds_can_Chnl_te.BDS_CAN_1_D, 16#123456, BDS_CAN_EXD_DU8, 2, ADR(data_au8[0]));
err_u16 := bds_can_sendData(bds_can_Chnl_te.BDS_CAN_2_D, 16#123456, BDS_CAN_EXD_DU8, 2, ADR(data_au8[0]));
err_u16 := bds_can_sendData(bds_can_Chnl_te.BDS_CAN_3_D, 16#123456, BDS_CAN_EXD_DU8, 2, ADR(data_au8[0]));
err_u16 := bds_can_sendData(bds_can_Chnl_te.BDS_CAN_4_D, 16#123456, BDS_CAN_EXD_DU8, 2, ADR(data_au8[0]));
