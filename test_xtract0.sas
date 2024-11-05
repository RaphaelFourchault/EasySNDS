%macro xTract_0(Datext=, tab_c=COHORTE, ext_t=201201);
		
		%let EXT_SOR = test.&tab_a._&ext_t.;
		proc sql ;
			%connectora ;
		 	CREATE TABLE LIB_EXT._PRS AS 
		  	SELECT * from connection to Oracle (
			SELECT
				c.ben_nir_psa 
			FROM &tab_c. c  
		    );
		        disconnect from oracle ; 
		quit ;
	
		/*data &EXT_SOR. (drop=BEN_NIR_PSA,PFS_EXE_NUM PFS_PRE_NUM PRS_MTT_NUM BEN_CMU_ORG);
			set LIB_EXT._PRS;
			if BEN_CMU_ORG = '075500017' then BEN_CMU_ORG_C='AAAAAAAAA';
			else if BEN_CTA_TYP = 89 then BEN_CMU_ORG_C='SSSSSSSSS';
			else if BEN_CTA_TYP in (91,92,93) then BEN_CMU_ORG_C='SSSSSSSSS';
			else BEN_CMU_ORG_C='XXXXXXXXX';*/
			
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
		/*run;
		
		proc delete data= LIB_EXT._PRS ; run;*/
		
%mend xTract_0;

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

/*Copie de la cohorte sous Oracle*/
%copie_cohorte(TabC=LIB_COH.&Ma_cohorte_m., TabO=&Ma_cohorte_m., Annee=&Annee_c.);

%xTract_0(Datext=&xDate., tab_c=&Ma_cohorte_m., ext_t=&ext.);