
/************************************************************************************************************************/
/** The Magic Loop	:)																									*/
/* Programme de boucle automatique permettant de mettre à jour et extraire les données Mois par Mois en Flux			*/
/* Application Extraction des actes  de Téléconsultation en Ville des médecins (PS Libéraux et Centres de santé)		*/
/* On récupère au final une Table COMPIL_CONSO dans la Work																*/ 
/* La requète fonctionne  sur tous les profils avec Date de soins														*/
/* Des questions ? Contact : Jérôme BROCCA Ministère/DNUM/SCN/SI Mutualisés des ARS : jerome.brocca@ars.sante.fr 		*/
/************************************************************************************************************************/


options LOCALE=FRENCH ;
option mprint symbolgen;

/** Etape 1 : On fait sa requête  **/
/*Extraction des Données sur 1 Mois de Flux avec sa propre requête */

/**Etape 2 : MACRO MA_REQUETE***/
/** On remplace et modifie sa propre  requête selon les 3 consignes suivantes : */
/* 1- la Table ER_PRS_F Avec l'Alias T1 */
/* 2- LA TABLE générée par la requete est WORK.CONSO */ 
/* 3-  On conserve les 2 lignes indiquées pour les conditions sur les dates de soins et de Flux **/
%MACRO MA_REQUETE;

/**On intègre Ci-dessous SA REQUETE (PROC SQL) en tenant compte des consignes précédentes **/
PROC SQL;
   CREATE TABLE WORK.CONSO AS 
   SELECT t4.BEN_IDT_ANO, 
          t1.BEN_NIR_PSA, t1.BEN_RNG_GEM, t1.EXE_SOI_DTD, t1.RGO_REM_TAU,
          t2.PHA_PRS_C13, t2.PHA_ACT_PRU, t2.PHA_ACT_QSN, 
          t3.PHA_MED_NOM, t3.PHA_ATC_L03, t3.PHA_ATC_CLA, t3.PHA_ATC_LIB 
                 
      FROM ORAVUE.ER_PHA_F t2, ORAVUE.ER_PRS_F t1, ORAVUE.IR_PHA_R t3, ORAVUE.IR_BEN_R t4

      WHERE (t2.DCT_ORD_NUM = t1.DCT_ORD_NUM AND t2.FLX_DIS_DTD = t1.FLX_DIS_DTD AND t2.FLX_EMT_NUM = t1.FLX_EMT_NUM AND 
           t2.FLX_EMT_ORD = t1.FLX_EMT_ORD AND t2.FLX_EMT_TYP = t1.FLX_EMT_TYP AND t2.FLX_TRT_DTD = t1.FLX_TRT_DTD AND 
           t2.PRS_ORD_NUM = t1.PRS_ORD_NUM AND t2.REM_TYP_AFF = t1.REM_TYP_AFF AND t2.ORG_CLE_NUM = t1.ORG_CLE_NUM 
			AND t2.PHA_PRS_C13 = t3.PHA_CIP_C13 
			AND t1.BEN_NIR_PSA = t4.BEN_NIR_PSA AND t1.BEN_RNG_GEM = t4.BEN_RNG_GEM)
		 AND  T1.FLX_DIS_DTD  = &DFLUX /** LIGNE A GARDER  La Date Flux de  ER_PRS est égale   à la MACRO DFLUX Partitionnement !!**/
	     AND  (T1.EXE_SOI_DTD between &DEBSOIN AND &FINSOIN ) /** LIGNE A GARDER  La Date de soins de ER_PRS est encadrée par Les macros Date de début et fin de soins**/
         AND t1.DPN_QLF NOT = 71 
		 AND t2.PHA_DEC_TOP = 'Z' AND t3.PHA_ATC_C03 = 'N04';
QUIT;

%MEND MA_REQUETE;


/**Etape 3 : PARAMETRES EN ENTREE***/

%LET BORNE = 1; /* 1 : Oui 0 : Non.  Indique si on a une Date de fin soins en paramètre de la requete. Si 0 La date de fin de soins sera celle du dernièr  mois dispo**/

%LET DEBUT = 20220601; /*Date de Début de Soins sous la forme AAAAMMJJ **/

%LET FIN = 20220630; /*Date de Fin de Soins sous la forme AAAAMMJJ. Modification du Paramètre non nécéssaire si BORNE=0 **/

%LET NBFLUX = 2; /* Indique le Nombre de mois de Flux prix en compte après Date de Fin de Soins  Modification du Paramètre non nécéssaire si si BORNE=0 **/

/**FIN DES PARAMETRES **/

/** MACRO MAGIC_LOOP **/
/** ...Et On appelle  MAGIC_LOOP **/

%m_magic_loop;


