(* --- Interface --- *)
(* Receives a CAN frame reported by the BDS CAN receive callback

Implement this method on an object registered with
registerCanRxCallback. It is called for frames received on the registered
channel. *)
METHOD CanRxCallback
VAR_INPUT
	(* BDS CAN channel that received the frame.*)
	chnl_e : RC4X.bds_can_Chnl_te;
	(* Frame format value supplied by BDS.*)
	format_u8 : USINT;
	(* CAN identifier supplied by BDS.*)
	id_u32 : UDINT;
	(* Number of data bytes in the frame.*)
	numBytes_u8 : USINT;
	(* Pointer to the frame data bytes.*)
	data_pau8 : POINTER TO USINT;
END_VAR
VAR
	chnl_u8                   : USINT;
	message_s                 : SAEJ1939.Message;
	ParameterGroupIterator_fb : SAEJ1939.ParameterGroupIterator;
	ParameterGroup_pfb        : POINTER TO SAEJ1939.ParameterGroup;
	pgn_u32                   : UDINT;
	i                         : DINT;
END_VAR

(* --- Implementation --- *)
IF format_u8 <> BDS_CAN_EXD_DU8 OR numBytes_u8 <> 8 THEN
	RETURN;
END_IF

IF NOT RC4X.can_chnlOrdinal(chnl_e, ordinal_u8 => chnl_u8) THEN
	RETURN;
END_IF

IF NOT ParameterGroupIterator_fb.Rx(TO_INT(chnl_u8)) THEN
	RETURN;
END_IF

(* Pre-load the message structure up-front.
   It might get reused if a parameter group fails to decode.
   Multiple groups can exist, albeit with different sources addresss on the same bus. *)
message_s.udArbitrationId := id_u32;

FOR i := 0 TO 7 DO
	message_s.abData[i] := data_pau8[i];
END_FOR

pgn_u32 := SAEJ1939.ID_TO_PGN(id_u32);

WHILE ParameterGroupIterator_fb.HasNext DO
	ParameterGroup_pfb := ParameterGroupIterator_fb.Next();

	(* This is just for static analysis.
	   Logically, if the iterator has a next, then asking for the next
	   will always answer non-zero. *)
	IF ParameterGroup_pfb = 0 THEN
		EXIT;
	END_IF

	(* Do not match against the full arbitration identifier, just the PGN only.
	   This ignores the priority and the source address. *)
	IF ParameterGroup_pfb^.PGN = pgn_u32 THEN
		IF ParameterGroup_pfb^.Decode(message_s) THEN
			EXIT;
		END_IF
	END_IF
END_WHILE
