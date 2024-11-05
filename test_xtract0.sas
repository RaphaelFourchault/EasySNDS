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