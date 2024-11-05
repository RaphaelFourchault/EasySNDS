option compress=yes;
options nosymbolgen;

%macro xTract_0(Datext=, tab_a=ER_PRS_F, tab_c=COHORTE, ext_t=201201);
		
		%let EXT_SOR = LIB_EXT.&tab_a._&ext_t.;
		proc sql ;
			%connectora ;
		 	CREATE TABLE LIB_EXT._PRS AS 
		  	SELECT * from connection to Oracle (
			SELECT
			 	a.*,
				c.num_enq, 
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
			
			/* Chiffrages des militaires, pas encore obligatoire

			FLX_EMT_NUM_C='AXXX';
			FLX_EMT_TYP_C='AXXX';
			ORG_CLE_NUM_C='AXXXXXXXXXX';
			ORG_CLE_NEW_C='AXXXXXXXXXX';
			RGM_GRG_COD_C='AXXX';
			RGM_COD_C='AXXX';
			GES_GRG_COD_C='AXXX';
			ORB_BSE_NUM_C='AXXXXXXX';
			ORG_AFF_BEN_C='AXXXXXXXXXX';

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
		
		proc delete data= LIB_EXT._PRS ; run;

%mend xTract_0;

%macro xTract_1(Datext=, tab_a=IR_BEN_R, tab_c=COHORTE, ext_t=201201);
		
		%let EXT_SOR = LIB_EXT.&tab_a._&ext_t.;
			proc sql ;
				%connectora ;
		 		CREATE TABLE LIB_EXT._REF AS 
		  		SELECT * from connection to Oracle (
				SELECT
				 	a.*,
					c.num_enq
				FROM &tab_a. a,
				 &tab_c. c  
			WHERE a.BEN_NIR_PSA = C.BEN_NIR_PSA);
		        disconnect from oracle ; 
			quit ;
		%if &tab_a. = IR_BEN_R %then %do;
			data &EXT_SOR. (drop=BEN_NIR_PSA /*BEN_NIR_ANO*/ ASS_NIR_ANO BEN_IDT_ANO);
				set LIB_EXT._REF;
			run;
			proc sql ;
				%connectora ;
			 	CREATE TABLE LIB_EXT._REF_ARC AS 
			  	SELECT * from connection to Oracle (
				SELECT
				 	a.*,
					c.num_enq
				FROM &tab_a._ARC a,
			    	 &tab_c. c  
			    WHERE a.BEN_NIR_PSA = C.BEN_NIR_PSA);
			        disconnect from oracle ; 
			quit ;
			data &EXT_SOR._ARC (drop=BEN_NIR_PSA /*BEN_NIR_ANO*/ ASS_NIR_ANO BEN_IDT_ANO);
				set LIB_EXT._REF_ARC;
			run;
		%end;
		%else %do;
			data &EXT_SOR. (drop=BEN_NIR_PSA);
				set LIB_EXT._REF;
			run;
		%end;
		proc delete data= LIB_EXT._REF ; run;
		proc delete data= LIB_EXT._REF_ARC ; run;

%mend xTract_1;

%macro xTract_7(Datext=, tab_a=ER_PRS_F, tab_b=ER_PHA_F, tab_c=COHORTE, ext_t=201201);
		
		%let EXT_SOR = LIB_EXT.&tab_b._&ext_t.;
		proc sql ;
			%connectora ;
		 	CREATE TABLE &EXT_SOR. AS 
		  	SELECT * from connection to Oracle (
			SELECT distinct
			 	b.* 
			FROM &tab_a. a,
		    	 &tab_b. b,
		    	 &tab_c. c  
		    WHERE a.FLX_DIS_DTD = TO_DATE(%str(%'&Datext%'),'ddmmyyyy')
			  AND a.BEN_NIR_PSA = C.BEN_NIR_PSA
			  AND ((a.EXE_SOI_DTD >= to_date(C.DT_DEB,'ddmmyyyy') AND a.EXE_SOI_DTD <= to_date(C.DT_FIN,'ddmmyyyy'))
			  	or a.EXE_SOI_DTD = to_date('01010001','ddmmyyyy'))
		      AND a.FLX_DIS_DTD = b.FLX_DIS_DTD 
		      AND a.FLX_EMT_NUM = b.FLX_EMT_NUM 
		      AND a.FLX_EMT_ORD = b.FLX_EMT_ORD 
		      AND a.FLX_EMT_TYP = b.FLX_EMT_TYP 
		      AND a.ORG_CLE_NUM = b.ORG_CLE_NUM 
		      AND a.FLX_TRT_DTD = b.FLX_TRT_DTD
		      AND a.DCT_ORD_NUM = b.DCT_ORD_NUM 
		          );
		        disconnect from oracle ; 
		quit ;

%mend xTract_7;
%macro xTract_9(Datext=, tab_a=ER_PRS_F, tab_b=ER_PHA_F, tab_c=COHORTE, ext_t=201201);
		
		%let EXT_SOR = LIB_EXT.&tab_b._&ext_t.;
		proc sql ;
			%connectora ;
		 	CREATE TABLE &EXT_SOR. AS 
		  	SELECT * from connection to Oracle (
			SELECT
			 	b.* 
			FROM &tab_a. a,
		    	 &tab_b. b,
		    	 &tab_c. c  
		    WHERE a.FLX_DIS_DTD = TO_DATE(%str(%'&Datext%'),'ddmmyyyy')
			  AND a.BEN_NIR_PSA = C.BEN_NIR_PSA
			  AND ((a.EXE_SOI_DTD >= to_date(C.DT_DEB,'ddmmyyyy') AND a.EXE_SOI_DTD <= to_date(C.DT_FIN,'ddmmyyyy'))
			  	or a.EXE_SOI_DTD = to_date('01010001','ddmmyyyy'))
		      AND a.FLX_DIS_DTD = b.FLX_DIS_DTD 
		      AND a.FLX_EMT_NUM = b.FLX_EMT_NUM 
		      AND a.FLX_EMT_ORD = b.FLX_EMT_ORD 
		      AND a.FLX_EMT_TYP = b.FLX_EMT_TYP 
		      AND a.ORG_CLE_NUM = b.ORG_CLE_NUM 
		      AND a.PRS_ORD_NUM = b.PRS_ORD_NUM 
		      AND a.FLX_TRT_DTD = b.FLX_TRT_DTD
		      AND a.DCT_ORD_NUM = b.DCT_ORD_NUM 
		      AND a.REM_TYP_AFF = b.REM_TYP_AFF        
		          );
		        disconnect from oracle ; 
		quit ;

%mend xTract_9;

/******************************************************************************/
/* V�rification du code d'erreur SAS : ABEND si erreur                        */
/******************************************************************************/
%macro chkErr;
  %if &syserr  > 4 %then %abort abend;
%mend chkErr;
/******************************************************************************/
/* Trace dans filref fTrace                                                   */
/* - Msg        : Message de trace                                            */
/******************************************************************************/
%macro trace(msg);
%put &msg;
data _null_;
  file fTrace mod;
  put "&msg";
run;
%mend trace;
/******************************************************************************/
/* Chronom�tre : Mode = [START|ISTART|ISTOP|STOP]                             */
/* Macro variables globales :                                                 */
/*   Chrono_Start Chrono_Stop Chrono_Interm_Start Chrono_Interm_Stop          */
/******************************************************************************/
%macro chrono(Mode);
  %global Chrono_Start Chrono_Stop Chrono_IStart Chrono_IStop ;
  %let Chrono_&Mode=%sysfunc(datetime(),datetime.);
%mend chrono;
/******************************************************************************/
/* Fournit le nombre d'observations dans une table                            */
/* - Lib        : Biblioth�que                                                */
/* - Table      : Table                                                       */
/* Macro variable globale : _Nobs_&Lib._&Table                                */
/******************************************************************************/
%macro Nobs(Lib,Table);
%global _Nobs_&Lib._&Table;
proc sql noprint;
  select Nobs format=commax18. into :_Nobs_&Lib._&Table
  from SASHELP.Vtable
  where Libname=upcase("&Lib") and Memname=upcase("&Table")
  ;
quit;
%mend Nobs;

%macro copie_cohorte(TabC=MASA_DD.TEST, TabO=COHORTE, Annee=NON);
	PROC SQL;
	   CREATE TABLE ORAUSER.IR_BEN_R_ECH AS 
	   SELECT DISTINCT  
	          BEN_NIR_PSA,
	          '01012021' AS DT_DEB,
        	  '31122022' AS DT_FIN
	      FROM &TabC.;
	QUIT;

	%if &Annee.=NON %then %do;
		proc sql; 
		create table ORAUSER.extract_OK as select 
			*
			from ORAUSER.IR_BEN_R_ECH;
		quit;
	%end;
	%else %do;
		proc sql; 
		create table ORAUSER.extract_OK as select 
			*
			from ORAUSER.IR_BEN_R_ECH
			/*where ANNEE_DET_N <= &Annee + 1*/ ;
		quit;
	%end;
%mend;
%macro EXT(Annee=2009,Etape=ALL,TabA=ER_PRS_F, TabB=ER_PHA_F, TabC=COHORTE, jointure=, aggr=, rep=);
	/* Initialisation *************************************************************/
	
	%let xDate=%sysfunc(date()); 
	%let xTime=%sysfunc(time());
	%let xTimeStamp=
	  %sysfunc(
	    year(&xdate),z4.)%sysfunc(
		  month(&xdate),z2.)%sysfunc(
		    day(&xdate),z2.)%sysfunc(
	         hour(&xTime),z2.)%sysfunc(
			   minute(&xTime),z2.)%sysfunc(
			     second(&xTime),z2.);

	%let ext_ben=%sysfunc(year(&xdate),z4.)%sysfunc(month(&xdate),z2.);

	filename fTrace "%sysfunc(pathname(SASDATA1))/&TabB._&xTimeStamp..txt";
	
	%trace(### BASE_PRESTA : Annee=&Annee TabA=&TabA. TabB=&TabB. TabC=&TabC. Etape=&Etape. jointure=&jointure. aggr=&aggr. rep=&rep.);
	
	%if &Etape=ALL %then %do;
	   %let _Deb=1; %let _Fin=12;
	%end; 
	%else %do;
	   %let _Deb=&Etape; %let _Fin=&Etape;
	%end;
	%chrono(START);
	%let Annee_1erJanv=%sysfunc(mdy(1,1,&Annee),ddmmyyn8.);
	%if &rep=NON %then %do;
		%if %sysfunc(exist(LIB_EXT.&TabB._&Annee.))=1 %then %do;
		       proc delete data= LIB_EXT.&TabB._&Annee. ; run;
		%end;
	%end;
	%do _i=&_Deb.  %to &_Fin.;
	  %let xDate=%sysfunc(intnx(MONTH,%sysfunc(inputn(&Annee_1erJanv,ddmmyy8.)),&_i),ddmmyyn8.);
	  /*** Extraction ***/
	  %chrono(ISTART);
	  %let ext=%sysfunc(mdy(&_i.,1,&Annee),ddmmyyn8.);
	  %if &jointure. = 0 %then %xTract_0(Datext=&xDate., tab_a= &TabA., tab_c=&TabC., ext_t=&ext.);
	  %if &jointure. = 1 %then %xTract_1(Datext=&xDate., tab_a= &TabA., tab_c=&TabC., ext_t=&ext.);
	  %if &jointure. = 7 %then %xTract_7(Datext=&xDate., tab_a= &TabA., tab_b=&TabB., tab_c=&TabC., ext_t=&ext.);
	  %if &jointure. = 9 %then %xTract_9(Datext=&xDate., tab_a= &TabA., tab_b=&TabB., tab_c=&TabC., ext_t=&ext.);
	  %if &TabB. = IR_BEN_R  %then %do;
		data LIB_EXT.&TabB._&ext_ben.;
			set LIB_EXT.&TabB._&ext.;
		run;
		proc delete data=LIB_EXT.&TabB._&ext.;
		run;
		data LIB_EXT.&TabB._ARC_&ext_ben.;
			set LIB_EXT.&TabB._&ext._ARC;
		run;
		proc delete data=LIB_EXT.&TabB._&ext._ARC;
		run;
	  %end;
	  %else %if &TabB. = IR_IMB_R  %then %do;
		data LIB_EXT.&TabB._&ext_ben.;
			set LIB_EXT.&TabB._&ext.;
		run;
		proc delete data=LIB_EXT.&TabB._&ext.;
		run;
	  %end;
	  %else %if &aggr=OUI %then %do;
		%if %sysfunc(exist(LIB_EXT.&TabB._&Annee.))=0 %then %do;
			data LIB_EXT.&TabB._&Annee.;
				set LIB_EXT.&TabB._&ext.;
			run;
			proc delete data=LIB_EXT.&TabB._&ext.;
			run;
			
		%end;
		%else %do;
			proc append base=LIB_EXT.&TabB._&Annee.  data=LIB_EXT.&TabB._&ext.;
			run;
			proc delete data=LIB_EXT.&TabB._&ext.;
			run;
		%end;
	  %end;
	  %chrono(ISTOP);
	  %Nobs(WORK,_Tempo);
  	  %chkErr;
	  %trace(### Etape : &_i - Date &xDate [&Chrono_IStart-&Chrono_IStop] (&syserr));	  
	%end;
	%chrono(STOP); 
	%trace(### BASE_PRESTA : Annee=&Annee FIN=LIB_EXT.&TabB._&Annee. [&Chrono_Start-&Chrono_Stop]);

%mend EXT;


%macro main(Ma_cohorte=cohorte., aggrega=OUI, reprise=NON,Annee_t=2010.,Etape_t=ALL,Archive=,BEN=OUI); 
	
	/*PRS*/
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_PRS_F&Archive., TabC=&Ma_cohorte., jointure=0, aggr=&aggrega., rep=&reprise.);
	/*Table BEN et IMB*/
	%if &BEN.=OUI %then %do;
		%EXT(Annee=&Annee_t.,Etape=1,TabA=IR_BEN_R, TabB=IR_BEN_R, TabC=&Ma_cohorte., jointure=1, aggr=&aggrega., rep=&reprise.);
		%EXT(Annee=&Annee_t.,Etape=1,TabA=IR_IMB_R, TabB=IR_IMB_R, TabC=&Ma_cohorte., jointure=1, aggr=&aggrega., rep=&reprise.);
	%end;
	
	/*tables avec 9 cl�s de jointure*/
	
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_ARO_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_CAM_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_TIP_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_BIO_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_PHA_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	%if &Annee_t =2006 %then %do;
		%put "-----------Pas UCD en 2006-------------";
	%end;
	%else %do;
		%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_UCD_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	%end;
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_DTR_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	%if &Annee_t =2006 %then %do;
		%put "-----------Pas TRS en 2006-------------";
	%end;
	%else %do;
		%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_TRS_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	%end;
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_ETE_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_INV_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_RAT_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	/*%if &Archive. =  %then %do;
		%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_LOT_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	%end;
	%else %do;
		%put "-----------Pas Archive pour LOT-------------";
	%end;*/
	/*  PAS ENVOYER ANO et CPT
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_ANO_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_CPT_F&Archive., TabC=&Ma_cohorte., jointure=9, aggr=&aggrega., rep=&reprise.);
	*/
	/*table avec 7 cl�s de jointure*/
	
	/*%EXT(Annee=&Annee_t.,Etape=&Etape_t.,TabA=ER_PRS_F&Archive., TabB=ER_DCT_F&Archive., TabC=&Ma_cohorte., jointure=7, aggr=&aggrega., rep=&reprise.);*/
	
%mend main;

/*Nom de la table cohorte*/
%let Ma_cohorte_m=IR_BEN_R_ECH;
/*ALL pour faire les 12 mois de l'ann�e sinon mettre le num�ro du mois*/
%let Etape_t_m=ALL;
/* OUI si on veut regrouper les tables mensuelles ou les tables uniques*/
%let aggrega_m=OUI;
/*NON pour traitement complet et OUI pour ne pas effacer la table aggr�g�e*/
%let reprise_m=NON;
%let Annee_c=NON;


/*R�pertoire o� stocker les donn�es*/
LIBNAME LIB_EXT "%sysget(HOME)/sasdata/sasdata1/EXTRACTION" ;
LIBNAME LIB_COH "%sysget(HOME)/sasdata/sasdata1/tests";



/*Copie de la cohorte sous Oracle*/
%copie_cohorte(TabC=LIB_COH.&Ma_cohorte_m., TabO=&Ma_cohorte_m., Annee=&Annee_c.);

/*Ann�e � partir de laquelle reprendre les extractions
Laisser � vide si depuis le d�but*/
%let reprise_a=;

/*Ann�e � partir de laquelle on arr�te les extractions
mettre NON si la totalit�*/
%let fin_a=NON;


%MACRO LANCEMENT_AUTO();
	proc sql;
	select SUBSTR(DT_DEB,5,4) into: ANN_DEB_DCIR
	from LIB_COH.&Ma_cohorte_m.;

	select input(substr(DT_FIN,5,4),4.)+3 into: ANN_FIN_DCIR
	from LIB_COH.&Ma_cohorte_m.;
	quit;

	data _null_ ;
		call symput('ANN_MAX_DCIR', cat(year(input("&sysdate9.",date9.))));
	run ;
	%if &reprise_a. = %then %let ANN_DEB_BCL=&ANN_DEB_DCIR.;
	%else %let ANN_DEB_BCL=&reprise_a.;
	
	%if &fin_a. ne NON %then %let ANN_FIN_DCIR=&fin_a.;

	%if &ANN_FIN_DCIR. > &ANN_MAX_DCIR. %then %let ANN_FIN_BCL=&ANN_MAX_DCIR.;
	%else %let ANN_FIN_BCL=&ANN_FIN_DCIR.;


	%do bcldcir=&ANN_DEB_BCL. %to &ANN_FIN_BCL.;
		%if &bcldcir.= &ANN_FIN_BCL. %then %let BEN_BCL=OUI;
		%else %let BEN_BCL=NON; 
		%if &bcldcir. < 2013 %then %let ARC_BCL=_&bcldcir.;
		%else %let ARC_BCL=;
		%main(Ma_cohorte=&Ma_cohorte_m., aggrega=&aggrega_m., reprise=&reprise_m.,Annee_t=&bcldcir.,Etape_t=&Etape_t_m.,Archive=&ARC_BCL.,BEN=&BEN_BCL.);
	%end;
%MEND LANCEMENT_AUTO;
%LANCEMENT_AUTO();

