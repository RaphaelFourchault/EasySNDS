/* Copie de la cohorte */ 

%macro copie_cohorte(TabC=MASA_DD.TEST, TabO=COHORTE, Annee=NON);
	PROC SQL;
	   CREATE TABLE ORAUSER.IR_BEN_R_ECH AS 
	   SELECT DISTINCT  
	          BEN_NIR_PSA,
	          '01JAN2000'd AS DT_DEB,
        	  '31DEC2099'd AS DT_FIN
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

/*Copie de la cohorte sous Oracle*/
%copie_cohorte(TabC=LIB_COH.&Ma_cohorte_m., TabO=&Ma_cohorte_m., Annee=&Annee_c.);
/*
%MACRO LANCEMENT_AUTO();
	proc sql;
	%let ANN_DEB_DCIR = 2012;
	%let ANN_FIN_DCIR = 2023;
	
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
%LANCEMENT_AUTO();*/