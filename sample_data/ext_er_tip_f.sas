/* Pour l'année 2018, pour er_tip_f */ 
/* Options pour vérifier la syntaxe sans exécuter le code */

/* options syntaxcheck obs=0; */

/* Ce programme extrait les données de ER_TIP_F avec clés de jointures de ER_PRS_F */ 

/* 1. Paramètres pour la magic loop */ 

%include "%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/variables_for_magic_loop.sas";

/* 2. Requête pour la magic loop */
%MACRO MA_REQUETE;

    PROC SQL;
        CREATE TABLE WORK.CONSO AS 
        SELECT 
            tip.*
        FROM orauser.dcir_joint_keys t1 
        JOIN oravue.er_tip_f tip 
        ON tip.DCT_ORD_NUM = t1.DCT_ORD_NUM AND tip.FLX_DIS_DTD = t1.FLX_DIS_DTD AND tip.FLX_EMT_NUM = t1.FLX_EMT_NUM AND 
           tip.FLX_EMT_ORD = t1.FLX_EMT_ORD AND tip.FLX_EMT_TYP = t1.FLX_EMT_TYP AND tip.FLX_TRT_DTD = t1.FLX_TRT_DTD AND 
           tip.PRS_ORD_NUM = t1.PRS_ORD_NUM AND tip.REM_TYP_AFF = t1.REM_TYP_AFF AND tip.ORG_CLE_NUM = t1.ORG_CLE_NUM 
        WHERE 
            T1.FLX_DIS_DTD  = &DFLUX /** LIGNE A GARDER  La Date Flux de  ER_PRS est �gale   � la MACRO DFLUX Partitionnement !!**/
    	    AND  (T1.EXE_SOI_DTD between &DEBSOIN AND &FINSOIN ) /** LIGNE A GARDER  La Date de soins de ER_PRS est encadr�e par Les macros Date de d�but et fin de soins**/
        ;
    QUIT;

%MEND dcir_tables_sample;

/* 3. Lancement de la magic loop */ 
/* Une table COMPIL_CONSO est créée */ 

%m_magic_loop;

/* 4. Copie de la table dans la bibliothèque sample */ 

data sample.er_tip_f;
    set work.compil_conso;
run;



/* Désactivation des options de vérification de la syntaxe */

options nosyntaxcheck obs=max;
