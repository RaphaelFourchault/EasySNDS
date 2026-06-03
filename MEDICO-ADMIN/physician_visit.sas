%let DEBUT = 20251201; /*Date de Debut de Soins sous la forme AAAAMMJJ, conserver le nom de la variable */
%let FIN = 20251231; /*Date de Fin de Soins sous la forme AAAAMMJJ, conserver le nom de la variable. */

/* ParamÃ¨tres pour la macro magic_loop - NE PAS MODIFIER */ 
%LET BORNE = 1; /* 1 : Oui 0 : Non.  Indique si on a une Date de fin soins en parametre de la requete. Si 0 La date de fin de soins sera celle du dernier  mois dispo*/
%LET NBFLUX = 0; /* Indique le Nombre de mois de Flux prix en compte apres Date de Fin de Soins  Modification du Parametre non necessaire si si BORNE=0 */

/* AnnÃ©es pour le traitement  des tables PMSI */
%let annee_debut = %substr(&DEBUT, 3, 2);
%let annee_fin = %substr(&FIN, 3, 2);

/* Si on fonctionne Ã  partir d'un Ã©chantillon, on doit s'assurer que la bibliothÃ¨que sample est bien dÃ©clarÃ©e */

%let chemin_sample = %sysget(HOME)/sasdata/sasdata1/sample;
LIBNAME sample "&chemin_sample";

%macro load_PMSI_data(produit,table);
    %do annee = &annee_debut %to &annee_fin;
        data orauser.sampT_&produit.&annee.&table;
            set sample.T_&produit.&annee.&table;
        run;
    %end;    
%mend load_PMSI_data;

%macro delete_PMSI_data(produit,table);
    %do annee = &annee_debut %to &annee_fin;
        proc sql;
            %connectora
            execute (
                DROP TABLE sampT_&produit.&annee.&table
            ) by oracle;
            disconnect from oracle;
        quit;
    %end;    
%mend load_PMSI_data;
/* Les Ã©chantillons sont stockÃ©s dans des tables SAS */
/* La gÃ©nÃ©ralisation en vue impose de stocker dans ORAUSER le temps de la crÃ©ation pour la rÃ©plicabilitÃ© (il faut requÃªter des tables ORACLE)*/ 

/* Ici, on a besoin des table ER_PRS_F, ER_ETE_F ET ER_PHA_F  du DCIR on les copie donc dans ORAUSER */ 

data orauser.sampER_PRS_F;
    set sample.ER_PRS_F;
run;

data orauser.sampER_ETE_F;
    set sample.ER_ETE_F;
run;

data orauser.sampER_PHA_F;
    set sample.ER_PHA_F;
run;

/* On charge Ã©galement les tables PMSI pour les annÃ©es d'Ã©tude */ 
%load_PMSI_data(MCO, CSTC);
%load_PMSI_data(MCO, FBSTC);
%load_PMSI_data(SSR, CSTC);
%load_PMSI_data(SSR, FBSTC);

/* On a Ã©galement besoin des tables ACE du MCO et du SSR */ 

/* On doit d'abord effectuer les jointures entr ER_PRS_F et la tables affineÃ©s, en sÃ©lectionnant les champs utiles. */

/* Lignes issues de ER_PRS_F sans ER_ETE_F ni ER_PHA_F */

proc sql; 
    %connectora; 
	CREATE TABLE work.PRS_without_ETE_PHA AS 
	SELECT * from connection to Oracle (
        SELECT
            prs.ben_nir_psa, 
            prs.ben_rng_gem,   
            prs.exe_soi_dtd AS visit_date, 
            NULL            AS care_site_source_value,
            CASE
                WHEN pfs_exe_num = prs_mtt_num THEN 1
                ELSE 0 
            END is_responsible_practitionner,
            prs.pfs_exe_num AS physician_id,
            prs.pse_spe_cod,
            prs.pse_act_nat,
			0 as ACE,
            /* ClÃ©s additionnelles d'identification d'une visite */
            prs.pfs_exe_num,
            prs.pfs_pre_num,
            prs.exe_soi_amd,
            prs.exe_soi_dtf, 
            prs.prs_nat_ref, 
            prs.org_cle_new,
            prs.etb_pre_fin,
            /* On conserve les clÃ©s de jointure du DCIR */
            prs.DCT_ORD_NUM,
            prs.FLX_DIS_DTD,
            prs.FLX_EMT_NUM, 
            prs.FLX_EMT_ORD,
            prs.FLX_EMT_TYP,
            prs.FLX_TRT_DTD, 
            prs.PRS_ORD_NUM,
            prs.REM_TYP_AFF,
            prs.ORG_CLE_NUM
        FROM 
            sampER_PRS_F prs 
            LEFT JOIN ER_ETE_F ete ON
                            prs.DCT_ORD_NUM = ete.DCT_ORD_NUM
                            AND prs.FLX_DIS_DTD = ete.FLX_DIS_DTD
                            AND prs.FLX_EMT_NUM = ete.FLX_EMT_NUM 
                            AND prs.FLX_EMT_ORD = ete.FLX_EMT_ORD
                            AND prs.FLX_EMT_TYP = ete.FLX_EMT_TYP
                            AND prs.FLX_TRT_DTD = ete.FLX_TRT_DTD 
                            AND prs.PRS_ORD_NUM = ete.PRS_ORD_NUM
                            AND prs.REM_TYP_AFF = ete.REM_TYP_AFF
                            AND prs.ORG_CLE_NUM = ete.ORG_CLE_NUM
            LEFT JOIN ER_PHA_F pha ON
                            prs.DCT_ORD_NUM = pha.DCT_ORD_NUM
                            AND prs.FLX_DIS_DTD = pha.FLX_DIS_DTD
                            AND prs.FLX_EMT_NUM = pha.FLX_EMT_NUM 
                            AND prs.FLX_EMT_ORD = pha.FLX_EMT_ORD
                            AND prs.FLX_EMT_TYP = pha.FLX_EMT_TYP
                            AND prs.FLX_TRT_DTD = pha.FLX_TRT_DTD 
                            AND prs.PRS_ORD_NUM = pha.PRS_ORD_NUM
                            AND prs.REM_TYP_AFF = pha.REM_TYP_AFF
                            AND prs.ORG_CLE_NUM = pha.ORG_CLE_NUM 
            WHERE ete.DCT_ORD_NUM   IS NULL
                AND ete.FLX_DIS_DTD IS NULL
                AND ete.FLX_EMT_NUM IS NULL
                AND ete.FLX_EMT_ORD IS NULL
                AND ete.FLX_EMT_TYP IS NULL
                AND ete.FLX_TRT_DTD IS NULL
                AND ete.PRS_ORD_NUM IS NULL
                AND ete.REM_TYP_AFF IS NULL
                AND ete.ORG_CLE_NUM IS NULL
                AND pha.DCT_ORD_NUM IS NULL
                AND pha.FLX_DIS_DTD IS NULL
                AND pha.FLX_EMT_NUM IS NULL
                AND pha.FLX_EMT_ORD IS NULL
                AND pha.FLX_EMT_TYP IS NULL
                AND pha.FLX_TRT_DTD IS NULL
                AND pha.PRS_ORD_NUM IS NULL
                AND pha.REM_TYP_AFF IS NULL
                AND pha.ORG_CLE_NUM IS NULL
                AND dpn_qlf <> '71' /*lignes qui ne font pas l'objet d'un remboursement */
                AND prs_dpn_qlp <> '71' /*lignes qui ne font pas l'objet d'un remboursement */
                AND prs.pfs_exe_num IS NOT NULL 
                AND prs.pfs_exe_num <> '00000000'
				AND prs.pse_spe_cod not in (0,99, 34) /*généraliste ou spécialiste*/
				AND prs.prs_nat_ref=prs.bse_prs_nat /*ligne correspondant à la prestation de référence du remboursement*/
        );
	disconnect from oracle ; 
QUIT;

proc freq data=orauser.PRS_without_ETE_PHA; tables prs_nat_ref;run;

/* Lignes issues de le jointure entre ER_PRS_F et ER_ETE_F, en filtrant les lignes transmises de l'hÃ´pital */
proc sql; create table actes as select * from  work.PRS_without_ETE_PHA a left
join oraval.ir_nat_v b on a.prs_nat_ref=b.prs_nat;run;
proc freq data=actes; tables prs_nat_lib /missing;run;

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.PRS_ETE_without_public_hospital AS 
	SELECT * from connection to Oracle (
        SELECT
            prs.ben_nir_psa, 
            prs.ben_rng_gem,   
            prs.exe_soi_dtd AS visit_date, 
            ete.etb_exe_fin AS care_site_source_value,
            CASE
                WHEN prs.pfs_exe_num = '00000000' THEN 0 
                WHEN prs.pfs_exe_num = prs_mtt_num THEN 1
                ELSE 0 
            END is_responsible_practitionner,
            prs.pfs_exe_num AS physician_id,
            prs.pse_spe_cod,
            prs.pse_act_nat,
			case 
				 when ete.mdt_cod = 7 then 1
				 else 0
			end ACE,
            /* ClÃ©s additionnelles d'identification d'une visite */
            prs.pfs_exe_num,
            prs.pfs_pre_num,
            prs.exe_soi_amd,
            prs.exe_soi_dtf, 
            prs.prs_nat_ref, 
            prs.org_cle_new,
            prs.etb_pre_fin,
            /* On conserve les clÃ©s de jointure du DCIR */
            prs.DCT_ORD_NUM,
            prs.FLX_DIS_DTD,
            prs.FLX_EMT_NUM, 
            prs.FLX_EMT_ORD,
            prs.FLX_EMT_TYP,
            prs.FLX_TRT_DTD, 
            prs.PRS_ORD_NUM,
            prs.REM_TYP_AFF,
            prs.ORG_CLE_NUM
        FROM 
            sampER_PRS_F prs 
            JOIN sampER_ETE_F ete ON
                            prs.DCT_ORD_NUM = ete.DCT_ORD_NUM
                            AND prs.FLX_DIS_DTD = ete.FLX_DIS_DTD
                            AND prs.FLX_EMT_NUM = ete.FLX_EMT_NUM 
                            AND prs.FLX_EMT_ORD = ete.FLX_EMT_ORD
                            AND prs.FLX_EMT_TYP = ete.FLX_EMT_TYP
                            AND prs.FLX_TRT_DTD = ete.FLX_TRT_DTD 
                            AND prs.PRS_ORD_NUM = ete.PRS_ORD_NUM
                            AND prs.REM_TYP_AFF = ete.REM_TYP_AFF
                            AND prs.ORG_CLE_NUM = ete.ORG_CLE_NUM
            JOIN IR_CET_V cet ON ete.ete_cat_cod = cet.etb_cat_cod
            WHERE 
                (cet.etb_cat_rg1 > 1203 AND ete.ete_cat_cod <> 114)
                OR ete.ete_cat_cod BETWEEN 362 AND 422 
                AND prs.dpn_qlf <> '71' /*lignes qui ne font pas l'objet d'un remboursement */
                AND prs.prs_dpn_qlp <> '71' /*lignes qui ne font pas l'objet d'un remboursement */
				AND ete.ETE_IND_TAA ne 1 or ete.ETE_IND_TAA is missing /*hors 71= pour information soins externes et hors T2A=1 = TAA publique*/
				AND ete.mdt_cod in (0, 7, 19)
				and prs.pse_spe_cod not in (0,99, 34)
);
	disconnect from oracle ;    
QUIT;
/*ou ajouter filtre sur mdt_cod : ne conserver que mdt_cod = 0 (centres de santé), 
7 (ACE cliniques), 19 (traitements et cures ambulatoires), peut etre 16 (à domicile) et 23 (chir ambulatoire) ?

/* Lignes issues de le jointure entre ER_PRS_F et ER_ETE_F, en filtrant les lignes transmises de l'hÃ´pital */
proc sql; create table actes_ete as select * from  orauser.PRS_ETE_without_hospital a left
join oraval.ir_nat_v b on a.prs_nat_ref=b.prs_nat;run;

proc freq data=actes_ete; tables prs_nat_lib / missing;run;

/* Lignes provenant des ACE en MCO et SSR */

/* MCO */

%macro ace_mco();
    proc sql; 
        %connectora;
    CREATE TABLE ORAUSER.ACE_MCO AS 
    SELECT * from connection to Oracle (
        %do annee = &annee_debut %to &annee_fin;
                %if &annee < 2016 %then %do;
                    SELECT
                        eta_num                         AS eta_num,
                        seq_num                         AS seq_num,
                        &annee                          AS annee,
                        cstc.nir_ano_17                 AS ben_nir_psa, 
                        COALESCE(cstc.rng_nai, '1')     AS ben_rng_gem,   
                        cstc.exe_soi_dtd                AS visit_date, 
                        eta_num                         AS care_site_source_value,
                        0                               AS is_responsible_practitionner,
                        NULL                            AS physician_id,
                        CASE 
                            WHEN fcstc.exe_spe LIKE '0%' THEN SUBSTR(fcstc.exe_spe, 2) 
                            ELSE fcstc.exe_spe 
                        END AS pse_spe_cod,
                        NULL                            AS pse_act_nat,
                        1                               AS ACE
                    FROM 
                        T_MCO&annee.CSTC cstc
                        JOIN T_MCO&annee.FcSTC fcstc 
                    USING(eta_num, seq_num)
                    WHERE fcstc.exe_spe IS NOT NULL and exe_spe not in (0, 19, 21, 24, 25, 26, 27, 
					28, 29, 30, 39, 40, 50, 51, 52, 53, 54, 55, 56, 57, 60, 61, 62, 53, 64, 65, 
					66, 67, 68, 99, 86, 87, 88, 89)/*on élimine tous les PS qui ne sont pas médecins*/
                    GROUP BY
                        eta_num,
                        seq_num,
                        cstc.nir_ano_17,
                        cstc.exe_soi_dtd,
                        CASE 
                            WHEN fcstc.exe_spe LIKE '0%' THEN SUBSTR(fcstc.exe_spe, 2) 
                            ELSE fcstc.exe_spe 
                        END /*on regroupe par jour et patient et spécialité medicale*/
                    %if &annee < &annee_fin %then UNION ALL;
                %end;
                %else %do; 
                    SELECT
                        eta_num                         AS eta_num,
                        seq_num                         AS seq_num,
                        &annee                          AS annee,
                        cstc.nir_ano_17                 AS ben_nir_psa, 
                        COALESCE(cstc.rng_nai, '1')     AS ben_rng_gem,   
                        cstc.exe_soi_dtd                AS visit_date, 
                        fcstc.eta_num_geo               AS care_site_source_value,
                        0                               AS is_responsible_practitionner,
                        NULL                            AS physician_id,
                        CASE 
                            WHEN fcstc.exe_spe LIKE '0%' THEN SUBSTR(fcstc.exe_spe, 2) 
                            ELSE fcstc.exe_spe 
                        END AS pse_spe_cod,
                        NULL                            AS pse_act_nat,
                        1                               AS ACE
                    FROM 
                        T_MCO&annee.CSTC cstc
                        JOIN T_MCO&annee.FCSTC fcstc 
                    USING(eta_num, seq_num)
                    WHERE fcstc.exe_spe IS NOT NULL and fcstc.exe_spe not in (0, 19, 21, 24, 25, 26, 27, 
					28, 29, 30, 39, 40, 50, 51, 52, 53, 54, 55, 56, 57, 60, 61, 62, 53, 64, 65, 
					66, 67, 68, 99, 86, 87, 88, 89)/*on élimine tous les PS qui ne sont pas médecins*/
                    GROUP BY
                        eta_num,
                        seq_num,
                        cstc.nir_ano_17,
                        cstc.exe_soi_dtd,
                        CASE 
                            WHEN fcstc.exe_spe LIKE '0%' THEN SUBSTR(fcstc.exe_spe, 2) 
                            ELSE fcstc.exe_spe 
                        END /*on regroupe par jour et patient et spécialité medicale*/
                    %if &annee < &annee_fin %then UNION ALL;
                %end;
            %end;     
            );
    disconnect from oracle ; 
    QUIT;
%mend ace_mco;

%ace_mco;


proc sql;
create table actes_mco as
select *
from orauser.ACE_MCO a
left join oraval.ir_spe_v b
on input(a.pse_spe_cod, best.) = b.pfs_spe_cod;
quit;
proc freq data=actes_mco; tables pfs_spe_lib / missing;run;
/* SSR */

%macro ace_ssr();
    proc sql; 
        %connectora;
    	CREATE TABLE ORAUSER.ACE_SSR AS 
    	SELECT * from connection to Oracle (
            %do annee = &annee_debut %to &annee_fin;
                %if &annee < 2017 %then %do;
                    SELECT
                        eta_num                         AS eta_num,
                        seq_num                         AS seq_num,
                        &annee                          AS annee,
                        cstc.nir_ano_17                 AS ben_nir_psa, 
                        COALESCE(cstc.rng_nai, '1')     AS ben_rng_gem,   
                        cstc.exe_soi_dtd                AS visit_date,
                        eta_num                         AS care_site_source_value,
                        0                               AS is_responsible_practitionner,
                        NULL                            AS physician_id,
                        CASE 
                            WHEN fcstc.exe_spe LIKE '0%' THEN SUBSTR(fcstc.exe_spe, 2) 
                            ELSE fcstc.exe_spe 
                        END AS pse_spe_cod,
                        NULL                            AS pse_act_nat,
						1 as ACE
                    FROM 
                        T_SSR&annee.CSTC cstc
                        JOIN T_SSR&annee.fcstc fcstc
                    USING(eta_num, seq_num)
                    WHERE fcstc.exe_spe IS NOT NULL and fcstc.exe_spe not in (0, 19, 21, 24, 25, 26, 27, 
					28, 29, 30, 39, 40, 50, 51, 52, 53, 54, 55, 56, 57, 60, 61, 62, 53, 64, 65, 
					66, 67, 68, 99, 86, 87, 88, 89)/*on élimine tous les PS qui ne sont pas médecins*/
					 GROUP BY
                        eta_num,
                        seq_num,
                        cstc.nir_ano_17,
                        cstc.exe_soi_dtd,
                        CASE 
                            WHEN fcstc.exe_spe LIKE '0%' THEN SUBSTR(fcstc.exe_spe, 2) 
                            ELSE fcstc.exe_spe 
                        END /*on regroupe par jour et patient et spécialité medicale*/
                    %if &annee < &annee_fin %then UNION ALL;
                %end;
                %else %do; 
                    SELECT
                        eta_num                         AS eta_num,
                        seq_num                         AS seq_num,
                        &annee                          AS annee,
                        cstc.nir_ano_17                 AS ben_nir_psa, 
                        COALESCE(cstc.rng_nai, '1')     AS ben_rng_gem,   
                        cstc.exe_soi_dtd                AS visit_date,
                        fcstc.eta_num_geo               AS care_site_source_value,
                        0                               AS is_responsible_practitionner,
                        NULL                            AS physician_id,
                        CASE 
                            WHEN fcstc.exe_spe LIKE '0%' THEN SUBSTR(fcstc.exe_spe, 2) 
                            ELSE fcstc.exe_spe 
                        END AS pse_spe_cod,
                        NULL                            AS pse_act_nat,
						1 as ACE
                    FROM 
                        T_SSR&annee.CSTC cstc
                        JOIN T_SSR&annee.fcstc fcstc
                    USING(eta_num, seq_num)
                    WHERE fcstc.exe_spe IS NOT NULL and fcstc.exe_spe not in (0, 19, 21, 24, 25, 26, 27, 
					28, 29, 30, 39, 40, 50, 51, 52, 53, 54, 55, 56, 57, 60, 61, 62, 53, 64, 65, 
					66, 67, 68, 99, 86, 87, 88, 89)/*on élimine tous les PS qui ne sont pas médecins*/
					 GROUP BY
                        eta_num,
                        seq_num,
                        cstc.nir_ano_17,
                        cstc.exe_soi_dtd,
                        CASE 
                            WHEN fcstc.exe_spe LIKE '0%' THEN SUBSTR(fcstc.exe_spe, 2) 
                            ELSE fcstc.exe_spe 
                        END /*on regroupe par jour et patient et spécialité medicale*/

                %end;
            %end;    
            );
    	disconnect from oracle ; 
    QUIT;
%mend ace_ssr;

%ace_ssr;


proc sql;
create table actes_mco as
select *
from orauser.ACE_MCO a
left join oraval.ir_spe_v b
on input(a.pse_spe_cod, best.) = b.pfs_spe_cod;
quit;
proc freq data=actes_mco; tables pfs_spe_lib / missing;run;
/* On procÃ¨de Ã  l'union des tables PMSI avec un visit_id */ 

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.all_ace AS 
	SELECT * from connection to Oracle (
        SELECT 
            RAWTOHEX(STANDARD_HASH(eta_num || seq_num || annee, 'SHA512')) AS visit_id,
            ben_nir_psa, 
            ben_rng_gem,   
            visit_date, 
            care_site_source_value,
            is_responsible_practitionner,
            physician_id,
            pse_spe_cod,
            pse_act_nat,
			ACE 
        FROM ace_mco 
        UNION ALL
        SELECT 
            RAWTOHEX(STANDARD_HASH(eta_num || seq_num || annee, 'SHA512')) AS visit_id,
            ben_nir_psa, 
            ben_rng_gem,   
            visit_date, 
            care_site_source_value,
            is_responsible_practitionner,
            physician_id,
            pse_spe_cod,
            pse_act_nat,
			ACE
        FROM ace_ssr            
        );
	disconnect from oracle ; 
QUIT;

/* On procÃ¨de Ã  l'union des tables DCIR */ 

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.all_dcir AS 
	SELECT * from connection to Oracle (
        SELECT 
            RAWTOHEX(STANDARD_HASH(ben_nir_psa || 
                ben_rng_gem || 
                visit_date || 
                COALESCE(physician_id, '') || 
                COALESCE(pfs_pre_num, '') || 
                COALESCE(care_site_source_value, '') || 
                exe_soi_amd || 
                COALESCE(exe_soi_dtf,visit_date) ||
                prs_nat_ref ||
                org_cle_new ||
                COALESCE(etb_pre_fin, ''), 'SHA512')) AS visit_id,
            ben_nir_psa, 
            CAST(ben_rng_gem AS VARCHAR(1)) AS ben_rng_gem,   
            visit_date, 
            care_site_source_value,
            is_responsible_practitionner,
            physician_id,
            CAST(pse_spe_cod AS VARCHAR(2)) AS pse_spe_cod,
            CAST(pse_act_nat AS VARCHAR(2)) AS pse_act_nat,
			ACE 
        FROM PRS_without_ETE_PHA 
        UNION ALL
        SELECT 
            RAWTOHEX(STANDARD_HASH(ben_nir_psa || 
                ben_rng_gem || 
                visit_date || 
                COALESCE(physician_id, '') || 
                COALESCE(pfs_pre_num, '') || 
                COALESCE(care_site_source_value, '') || 
                exe_soi_amd || 
                COALESCE(exe_soi_dtf,visit_date) ||
                prs_nat_ref ||
                org_cle_new ||
                COALESCE(etb_pre_fin, ''), 'SHA512')) AS visit_id,
            ben_nir_psa, 
            CAST(ben_rng_gem AS VARCHAR(1)) AS ben_rng_gem,   
            visit_date, 
            care_site_source_value,
            is_responsible_practitionner,
            physician_id,
            CAST(pse_spe_cod AS VARCHAR(2)) AS pse_spe_cod,
            CAST(pse_act_nat AS VARCHAR(2)) AS pse_act_nat ,
			ACE
        FROM PRS_ETE_without_hospital            
        );
	disconnect from oracle ; 
QUIT;

/* Union DCIR et ACE */ 

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.all_visits AS 
	SELECT * from connection to Oracle (
        SELECT * FROM all_dcir
        UNION ALL
        SELECT * FROM all_ace           
        );
	disconnect from oracle ; 
QUIT;

/* Table finale physician_visit */ 
/* On va maintenant joindre avec CARE_SITE pour rÃ©cupÃ©rer care_site_id, calculer le visit_id avec ce nouveau care_site_id et crÃ©er la variable physician_specialty */

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.physician_visit AS 
	SELECT * from connection to Oracle (
        SELECT 
            RAWTOHEX(STANDARD_HASH(av.visit_id || 
                COALESCE(cs.care_site_id,'') , 'SHA512')) AS visit_id,
            av.ben_nir_psa, 
            av.ben_rng_gem,   
            av.visit_date, 
            COALESCE(cs.care_site_id, av.care_site_source_value) AS care_site_id, /* on garde le care_site_source_value si besoin */
            av.is_responsible_practitionner,
            av.physician_id,
            CASE 
                WHEN av.pse_act_nat IN ('0', '99') THEN av.pse_spe_cod
                WHEN av.pse_spe_cod IN ('0', '99') THEN av.pse_act_nat
            END physician_specialty
        FROM all_visits av  
        LEFT JOIN care_site cs ON av.care_site_source_value = cs.care_site_registration_number
        );
	disconnect from oracle ; 
QUIT;

/* Suppression des tables intermÃ©diaires */ 

proc sql;
    %connectora
    execute (
        DROP TABLE sampER_PRS_F
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE sampER_ETE_F
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE sampER_PHA_F
    ) by oracle;
    disconnect from oracle;
quit;

%delete_PMSI_data(MCO, CSTC);
%delete_PMSI_data(MCO, FBSTC);
%delete_PMSI_data(SSR, CSTC);
%delete_PMSI_data(SSR, FBSTC);


proc sql;
    %connectora
    execute (
        DROP TABLE PRS_without_ETE_PHA
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE PRS_ETE_without_hospital
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE ACE_MCO
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE ACE_SSR
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE all_dcir
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE all_ace
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE all_visits
    ) by oracle;
    disconnect from oracle;
quit;



proc sql; create table orauser.physician_visitok as select
* from orauser.physician_visit a left join orauser.provider b
on a.physician_id = b.pfs_pfs_num and a.visit_date
between b.validity_start_date and b.validity_end_date;
quit;

data orauser.physician_visit; set orauser.physician_visitok;
    validity_start_date_str = put(datepart(validity_start_date), yymmddd10.);
    validity_end_date_str = put(datepart(validity_end_date), yymmddd10.);
    
    /* Formatage au format YYYY-MM-DD (identique à Python) */
    validity_start_date_formatted = put(year(datepart(validity_start_date)), 4.) || '-' ||
                                   put(month(datepart(validity_start_date)), z2.) || '-' ||
                                   put(day(datepart(validity_start_date)), z2.);
    
    validity_end_date_formatted = put(year(datepart(validity_end_date)), 4.) || '-' ||
                                 put(month(datepart(validity_end_date)), z2.) || '-' ||
                                 put(day(datepart(validity_end_date)), z2.);
    
    /* Concaténation des trois éléments (identique à Python) */
    practice_id_str = strip(physician_id) || 
                         strip(validity_start_date_formatted) || 
                         strip(validity_end_date_formatted);
    
    /* Calcul du hachage SHA-256 */
    practice_id = lowcase(put(sha256(practice_id_str), $hex64.));
	run;

proc sql;
    %connectora
    execute (
        DROP TABLE physician_visitok
    ) by oracle;
    disconnect from oracle;
quit;
