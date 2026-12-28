(* --- Interface --- *)
{attribute 'analysis' := '-19, -39'}
FUNCTION_BLOCK SAEJ1939Transmitter
VAR_INPUT
	(* BDS CAN channel that received the frame.*)
	chnl_e        : RC4X.bds_can_Chnl_te;
	now_ms_u64    : SAEJ1939.MS;
	minAge_ms_u64 : SAEJ1939.MS := 0;
	maxAge_ms_u64 : SAEJ1939.MS := 0;
END_VAR
VAR_OUTPUT
END_VAR
VAR
	chnl_u8                   : USINT;
	ParameterGroupIterator_fb : SAEJ1939.ParameterGroupIterator;
	ParameterGroups_apfb      : ARRAY[0..7] OF POINTER TO SAEJ1939.ParameterGroup;
	numParameterGroups_s32    : DINT := 0;
END_VAR
VAR_TEMP
	message_s  : SAEJ1939.Message;
	age_ms_u64 : SAEJ1939.MS;
	s32        : DINT;
	err_u16    : UINT;
	l          : BOOL;
END_VAR

(* --- Implementation --- *)
IF NOT RC4X.can_chnlOrdinal(chnl_e, ordinal_u8 => chnl_u8) THEN
	RETURN;
END_IF

IF NOT ParameterGroupIterator_fb.Tx(TO_INT(chnl_u8)) THEN
	RETURN;
END_IF

numParameterGroups_s32 := LOWER_BOUND(ParameterGroups_apfb, 1);

WHILE ParameterGroupIterator_fb.HasNext AND numParameterGroups_s32 <= UPPER_BOUND(ParameterGroups_apfb, 1) DO
	ParameterGroups_apfb[numParameterGroups_s32] := ParameterGroupIterator_fb.Next();
	age_ms_u64                                   := ParameterGroups_apfb[numParameterGroups_s32]^.Age(now_ms_u64);

	(* Filter the parameter groups for this channel.
	   Retain for transmission only for those groups that pass. *)
	IF age_ms_u64 < minAge_ms_u64 THEN
		;
	ELSIF minAge_ms_u64 < maxAge_ms_u64 AND age_ms_u64 > maxAge_ms_u64 THEN
		;
	ELSE
		numParameterGroups_s32 := numParameterGroups_s32 + 1;
	END_IF
END_WHILE

s32 := 0;

WHILE s32 < numParameterGroups_s32 DO
	IF ParameterGroups_apfb[s32]^.Encode(sMessage => message_s) THEN
		err_u16 := bds_can_sendData(chnl_e, message_s.udArbitrationId, BDS_CAN_EXD_DU8, 8, ADR(message_s.abData[0]));

		(* Give up if an error occurs. *)
		IF 0 <> err_u16 THEN
			EXIT;
		END_IF

		l := ParameterGroups_apfb[s32]^.Timestamp = now_ms_u64;
	END_IF

	s32 := s32 + 1;
END_WHILE
