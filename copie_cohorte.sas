%macro copie_cohorte(TabC=MASA_DD.TEST, TabO=COHORTE, Annee=NON);
	PROC SQL;
	   CREATE TABLE ORAUSER.IR_BEN_R_ECH AS 
	   SELECT DISTINCT  
	          BEN_NIR_PSA,
	          '01012021' AS DT_DEB,
        	  '31122022' AS DT_FIN
	      FROM &TabC.;
	QUIT;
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
LIBNAME LIB_COH "%sysget(HOME)/sasdata/sasdata1/tests";

/*Copie de la cohorte sous Oracle*/
%copie_cohorte(TabC=LIB_COH.&Ma_cohorte_m., TabO=&Ma_cohorte_m., Annee=&Annee_c.);
