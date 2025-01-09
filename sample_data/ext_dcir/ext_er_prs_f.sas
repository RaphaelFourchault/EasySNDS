/* Macro pour constituer l'extraction de la table des prestations ER_PRS_F */ 

/* A. Extraction des clés de jointures de ER_PRS_F */ 

%macro ext_join_keys_dcir();
    /* 1. requête pour la magic loop */ 
    %MACRO MA_REQUETE;

        PROC SQL;
            CREATE TABLE WORK.CONSO AS 
            SELECT 
                t1.DCT_ORD_NUM,
                t1.FLX_DIS_DTD,
                t1.FLX_EMT_NUM,
                t1.FLX_EMT_ORD,
                t1.FLX_EMT_TYP,
                t1.FLX_TRT_DTD, 
                t1.PRS_ORD_NUM,
                t1.REM_TYP_AFF,
                t1.ORG_CLE_NUM,
                t1.exe_soi_dtd,
                t1.exe_soi_dtf
            FROM ORAVUE.ER_PRS_F t1 
            JOIN orauser.IR_BEN_R_ECH ir 
            ON t1.ben_nir_psa = ir.ben_nir_psa AND t1.ben_rng_gem = ir.ben_rng_gem
            WHERE 
                T1.FLX_DIS_DTD  = &DFLUX /** LIGNE A GARDER  La Date Flux de  ER_PRS est �gale   � la MACRO DFLUX Partitionnement !!**/
        	    AND  (T1.EXE_SOI_DTD between &DEBSOIN AND &FINSOIN ) /** LIGNE A GARDER  La Date de soins de ER_PRS est encadr�e par Les macros Date de d�but et fin de soins**/
            ;
        QUIT;

    %MEND MA_REQUETE;

    /* 2. Lancement de la magic loop */ 
    /* Une table COMPIL_CONSO est créée */ 

    %m_magic_loop;

    /* 3. Copie de la table dans Oracle */

    PROC SQL;
    	CREATE TABLE ORAUSER.dcir_joint_keys AS 
    	SELECT * FROM work.compil_conso;
    QUIT;

%mend ext_join_keys_dcir;


/* B. Extraction de la table ER_PRS_F */ 

%macro ext_er_prs_f();

    /* 1. Requête pour la magic loop */ 

    %MACRO MA_REQUETE;
        PROC SQL;
            CREATE TABLE WORK.CONSO AS 
            SELECT 
                t1.*
            FROM ORAVUE.ER_PRS_F t1 
            JOIN orauser.dcir_joint_keys jk
            ON jk.DCT_ORD_NUM = t1.DCT_ORD_NUM AND jk.FLX_DIS_DTD = t1.FLX_DIS_DTD AND jk.FLX_EMT_NUM = t1.FLX_EMT_NUM AND 
               jk.FLX_EMT_ORD = t1.FLX_EMT_ORD AND jk.FLX_EMT_TYP = t1.FLX_EMT_TYP AND jk.FLX_TRT_DTD = t1.FLX_TRT_DTD AND 
               jk.PRS_ORD_NUM = t1.PRS_ORD_NUM AND jk.REM_TYP_AFF = t1.REM_TYP_AFF AND jk.ORG_CLE_NUM = t1.ORG_CLE_NUM 
        
            WHERE 
                T1.FLX_DIS_DTD  = &DFLUX /** LIGNE A GARDER  La Date Flux de  ER_PRS est �gale   � la MACRO DFLUX Partitionnement !!**/
        	    AND  (T1.EXE_SOI_DTD between &DEBSOIN AND &FINSOIN ) /** LIGNE A GARDER  La Date de soins de ER_PRS est encadr�e par Les macros Date de d�but et fin de soins**/
            ;
        QUIT;

    %MEND MA_REQUETE;

    /* 2. Lancement de la magic loop */ 
    /* Une table COMPIL_CONSO est créée */ 

    %m_magic_loop;

    /* 3. Copie de la table copil conso dans la bibliothèque sample */ 

    data sample.er_prs_f;
        set work.compil_conso;
    run; 

%mend ext_er_prs_f; 

options nosyntaxcheck obs=max;
