%let EXT_SOR = LIB_EXT.&tab_a._&ext_t.;
proc sql ;
	%connectora ;
 	CREATE TABLE LIB_EXT._PRS AS 
  	SELECT * from connection to Oracle (
	SELECT
	 	a.*,
		c.ben_nir_psa, 
		case when INSTR(a.PFS_EXE_NUM,'A') > 0 then 'AXXXXXXXX' 
		when INSTR(a.PFS_EXE_NUM,'B') > 0 then 'AXXXXXXXX'
		when INSTR(a.PFS_EXE_NUM,'.') > 0 then 'AXXXXXXXX'
		else 'A'||substr(LPAD(MOD(to_number(a.PFS_EXE_NUM+1234567),99999999),8,'0'),1,16) end as PFS_EXE_NUM_C,
		case when INSTR(a.PFS_PRE_NUM,'A') > 0 then 'AXXXXXXXX' 
		when INSTR(a.PFS_PRE_NUM,'B') > 0 then 'AXXXXXXXX'
		when INSTR(a.PFS_PRE_NUM,'.') > 0 then 'AXXXXXXXX'
		else 'A'||substr(LPAD(MOD(to_number(a.PFS_PRE_NUM+1234567),99999999),8,'0'),1,16) end as PFS_PRE_NUM_C,
		case when INSTR(a.PRS_MTT_NUM,'A') > 0 then 'AXXXXXXXX' 
		when INSTR(a.PRS_MTT_NUM,'B') > 0 then 'AXXXXXXXX'
		when INSTR(a.PRS_MTT_NUM,'.') > 0 then 'AXXXXXXXX'
		else 'A'||substr(LPAD(MOD(to_number(a.PRS_MTT_NUM+1234567),99999999),8,'0'),1,16) end as PRS_MTT_NUM_C,
		case when INSTR(a.PSP_PPS_NUM,'A') > 0 then 'AXXXXXXXXXXXX' 
		when INSTR(a.PSP_PPS_NUM,'B') > 0 then 'AXXXXXXXXXXXX'
		when INSTR(a.PSP_PPS_NUM,'.') > 0 then 'AXXXXXXXXXXXX'
		else 'A'||substr(LPAD(MOD(to_number(a.PSP_PPS_NUM+12345678901),99999999999),12,'0'),1,20) end as PSP_PPS_NUM_C
	FROM &tab_a. a,
    	 &tab_c. c  
    WHERE a.FLX_DIS_DTD = TO_DATE(%str(%'&Datext%'),'ddmmyyyy')
	  AND a.BEN_NIR_PSA = C.BEN_NIR_PSA
	  AND ((a.EXE_SOI_DTD >= to_date(C.DT_DEB,'ddmmyyyy') AND a.EXE_SOI_DTD <= to_date(C.DT_FIN,'ddmmyyyy'))
	  	or a.EXE_SOI_DTD = to_date('01010001','ddmmyyyy'))
          );
        disconnect from oracle ; 
quit ;

data &EXT_SOR. (drop=BEN_NIR_PSA /*PFS_EXE_NUM PFS_PRE_NUM PRS_MTT_NUM BEN_CMU_ORG*/);
	set LIB_EXT._PRS;
	if BEN_CMU_ORG = '075500017' then BEN_CMU_ORG_C='AAAAAAAAA';
	else if BEN_CTA_TYP = 89 then BEN_CMU_ORG_C='SSSSSSSSS';
	else if BEN_CTA_TYP in (91,92,93) then BEN_CMU_ORG_C='SSSSSSSSS';
	else BEN_CMU_ORG_C='XXXXXXXXX';
	
	/* Chiffrages des militaires, pas encore obligatoir
	FLX_EMT_NUM_C='AXXX';
	FLX_EMT_TYP_C='AXXX';
	ORG_CLE_NUM_C='AXXXXXXXXXX';
	ORG_CLE_NEW_C='AXXXXXXXXXX';
	RGM_GRG_COD_C='AXXX';
	RGM_COD_C='AXXX';
	GES_GRG_COD_C='AXXX';
	ORB_BSE_NUM_C='AXXXXXXX';
	ORG_AFF_BEN_C='AXXXXXXXXXX'
	FLX_EMT_NUM_C='A'||put(md5(put(FLX_EMT_NUM,Hex.)!!put(37,Hex.)),hex3.);
	FLX_EMT_TYP_C='A'||put(md5(put(FLX_EMT_TYP,Hex.)!!put(35,Hex.)),hex3.);
	ORG_CLE_NUM_C='A'||put(md5(put(ORG_CLE_NUM,Hex.)!!put(31,Hex.)),hex10.); 
	ORG_CLE_NEW_C='A'||put(md5(put(ORG_CLE_NEW,Hex.)!!put(31,Hex.)),hex10.);
	RGM_GRG_COD_C='A'||put(md5(put(RGM_GRG_COD,Hex.)!!put(34,Hex.)),hex3.);
	RGM_COD_C='A'||put(md5(put(RGM_COD,Hex.)!!put(33,Hex.)),hex3.);
	GES_GRG_COD_C='A'||put(md5(put(GES_GRG_COD,Hex.)!!put(29,Hex.)),hex3.);
	ORB_BSE_NUM_C='A'||put(md5(put(ORB_BSE_NUM,Hex.)!!put(43,Hex.)),hex7.);
	ORG_AFF_BEN_C='A'||put(md5(put(ORG_AFF_BEN,Hex.)!!put(41,Hex.)),hex10.);*/
run;

proc delete data= LIB_EXT._PRS ; run
	
%let ext_t='01_2021'
%let tab_a=ER_PRS_F
%let tab_c=IR_BEN_R_ECH
%let Datext='012021'
