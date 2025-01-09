/* Macro pour extraire les tables affinées du DCIR, grâce aux clés de jointures de ER_PRS_F */ 

%macro ext_dcir(table, nb_cles=9);
/* Extraction des données pour la table ER_table_F */ 
    %if &nb_cles = 7 %then %do ;
        %MACRO MA_REQUETE;

            PROC SQL;
                CREATE TABLE WORK.CONSO AS 
                SELECT 
                    &table..*
                FROM orauser.dcir_joint_keys t1 /* Sélection des ligne de la table ER_&table._F correspondant aux clés de jointure de ER_PRS_F sélectionnées */ 
                JOIN oravue.er_&table._f &table 
                ON &table..DCT_ORD_NUM = t1.DCT_ORD_NUM AND &table..FLX_DIS_DTD = t1.FLX_DIS_DTD AND &table..FLX_EMT_NUM = t1.FLX_EMT_NUM AND 
                   &table..FLX_EMT_ORD = t1.FLX_EMT_ORD AND &table..FLX_EMT_TYP = t1.FLX_EMT_TYP AND &table..FLX_TRT_DTD = t1.FLX_TRT_DTD  AND &table..ORG_CLE_NUM = t1.ORG_CLE_NUM 
                WHERE 
                    T1.FLX_DIS_DTD  = &DFLUX /** LIGNE A GARDER  La Date Flux de  ER_PRS est �gale   � la MACRO DFLUX Partitionnement !!**/
            	    AND  (T1.EXE_SOI_DTD between &DEBSOIN AND &FINSOIN ) /** LIGNE A GARDER  La Date de soins de ER_PRS est encadr�e par Les macros Date de d�but et fin de soins**/
                ;
            QUIT;
        
        %MEND MA_REQUETE;
        
        /* Lancement de la magic loop */ 
        /* Une table COMPIL_CONSO est créée */ 
        
        %m_magic_loop;
        
        /* Copie de la table dans la bibliothèque sample */ 
        
        data sample.er_&table._f;
            set work.compil_conso;
        run;
    %end;
    %else %do;
        %MACRO MA_REQUETE;

            PROC SQL;
                CREATE TABLE WORK.CONSO AS 
                SELECT 
                    &table..*
                FROM orauser.dcir_joint_keys t1 /* Sélection des ligne de la table ER_&table._F correspondant aux clés de jointure de ER_PRS_F sélectionnées */ 
                JOIN oravue.er_&table._f &table 
                ON &table..DCT_ORD_NUM = t1.DCT_ORD_NUM AND &table..FLX_DIS_DTD = t1.FLX_DIS_DTD AND &table..FLX_EMT_NUM = t1.FLX_EMT_NUM AND 
                   &table..FLX_EMT_ORD = t1.FLX_EMT_ORD AND &table..FLX_EMT_TYP = t1.FLX_EMT_TYP AND &table..FLX_TRT_DTD = t1.FLX_TRT_DTD AND 
                   &table..PRS_ORD_NUM = t1.PRS_ORD_NUM AND &table..REM_TYP_AFF = t1.REM_TYP_AFF AND &table..ORG_CLE_NUM = t1.ORG_CLE_NUM 
                WHERE 
                    T1.FLX_DIS_DTD  = &DFLUX /** LIGNE A GARDER  La Date Flux de  ER_PRS est �gale   � la MACRO DFLUX Partitionnement !!**/
            	    AND  (T1.EXE_SOI_DTD between &DEBSOIN AND &FINSOIN ) /** LIGNE A GARDER  La Date de soins de ER_PRS est encadr�e par Les macros Date de d�but et fin de soins**/
                ;
            QUIT;

        %MEND MA_REQUETE;

        /* 3. Lancement de la magic loop */ 
        /* Une table COMPIL_CONSO est créée */ 

        %m_magic_loop;

        /* 4. Copie de la table dans la bibliothèque sample */ 

        data sample.er_&table._f;
            set work.compil_conso;
        run;
    %end; 
%mend ext_dcir;