%let DEBUT = 2020101; /*Date de Debut de Soins sous la forme AAAAMMJJ, conserver le nom de la variable */
%let FIN = 20231231; /*Date de Fin de Soins sous la forme AAAAMMJJ, conserver le nom de la variable. */

/* Paramètres pour la macro magic_loop - NE PAS MODIFIER */ 
%LET BORNE = 1; /* 1 : Oui 0 : Non.  Indique si on a une Date de fin soins en parametre de la requete. Si 0 La date de fin de soins sera celle du dernier  mois dispo*/
%LET NBFLUX = 0; /* Indique le Nombre de mois de Flux prix en compte apres Date de Fin de Soins  Modification du Parametre non necessaire si si BORNE=0 */

/* Etape 1 */ 
/* Récupérer les mois et années des localisations */ 
/* Créer les clés de jointure */ 

/* Etape 2 */ 
/* Récupérer l'identifiant de localisation correspondant à 
la date et au code de la CNAM */ 

/* Si on fonctionne à  partir d'un échantillon, on doit s'assurer que la 
bibliothèque sample est bien déclarée */

%let chemin_sample = %sysget(HOME)/sasdata/sasdata1/sample;
LIBNAME sample "&chemin_sample";

/* Les échantillons sont stockés dans des tables SAS */
/* La généralisation en vue impose de stocker dans ORAUSER le temps de la 
création pour la réplicabilité (il faut reqêter des tables ORACLE)*/ 

/* Ici, on a besoin des table ER_PRS_F, ER_PHA_F, ER_UCD_F du DCIR on les copie donc dans ORAUSER */ 

data orauser.sampER_PRS_F;
    set sample.ER_PRS_F;
run;

data orauser.sampER_PHA_F;
    set sample.ER_PHA_F;
run;

data orauser.sampER_UCD_F;
    set sample.ER_UCD_F;
run;

/* On doit d'abord effectuer les jointures entr ER_PRS_F et les deux tables 
affineées, en sélectionnant les champs utiles. */
/* Jointure ER_UCD_F Rappel : on voulait garder les clés de jointure, 
et il faut récupérer les identifiants d'une visite */ 

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.PRS_UCD AS 
	SELECT * from connection to Oracle (
	   	SELECT   
            prs.ben_nir_psa, 
            prs.ben_rng_gem,   
            prs.pre_pre_dtd AS prescription_date,
            prs.exe_soi_dtd AS collection_date, 
            NULL            AS pharmacist_id,
            prs.pfs_pre_num AS prescriptor_id,
            prs.etb_pre_fin AS hospital_source_value,
            CAST(SUBSTR(ucd.ucd_ucd_cod,-7) AS VARCHAR2(13)) AS drug_source_value,
            SIGN(prs.prs_act_qte)* ucd.ucd_dlv_nbr AS quantity_source_value,
            /* Clés additionnelles d'identification d'une visite */
            prs.exe_soi_amd,
            prs.exe_soi_dtf, 
            prs.prs_nat_ref, 
            prs.org_cle_new,
            prs.etb_pre_fin,
            /* On conserve les clés de jointure du DCIR */
            DCT_ORD_NUM,
            FLX_DIS_DTD,
            FLX_EMT_NUM, 
            FLX_EMT_ORD,
            FLX_EMT_TYP,
            FLX_TRT_DTD, 
            PRS_ORD_NUM,
            REM_TYP_AFF,
            ORG_CLE_NUM
	    FROM 
			sampER_PRS_F prs
            JOIN sampER_UCD_F ucd USING(
                            DCT_ORD_NUM,
                            FLX_DIS_DTD,
                            FLX_EMT_NUM, 
                            FLX_EMT_ORD,
                            FLX_EMT_TYP,
                            FLX_TRT_DTD, 
                            PRS_ORD_NUM,
                            REM_TYP_AFF,
                            ORG_CLE_NUM
                            )
        WHERE prs.etb_pre_fin IS NOT NULL /* On veut connaÃ®tre l'Ã©tablissement */ 
           AND ucd.ucd_ucd_cod IS NOT NULL /* Un mÃ©dicament doit Ãªtre renseignÃ© */ 
        );
	disconnect from oracle ; 
QUIT;

/* Jointure ER_PHA_F */ 
proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.PRS_PHA AS 
	SELECT * from connection to Oracle (
	   	SELECT   
            prs.ben_nir_psa, 
            prs.ben_rng_gem,   
            prs.pre_pre_dtd AS prescription_date,
            prs.exe_soi_dtd AS collection_date,
            prs.pfs_exe_num AS pharmacist_id, 
            prs.pfs_pre_num AS prescriptor_id,
            NULL            AS hospital_id,
            CAST(pha.pha_prs_c13 AS VARCHAR2(13)) AS drug_source_value,
            pha.pha_act_qsn AS quantity_source_value,
            /* Clés additionnelles d'identification d'une visite */
            prs.exe_soi_amd,
            prs.exe_soi_dtf, 
            prs.prs_nat_ref, 
            prs.org_cle_new,
            prs.etb_pre_fin,
            /* On conserve les clés de jointure du DCIR */
            DCT_ORD_NUM,
            FLX_DIS_DTD,
            FLX_EMT_NUM, 
            FLX_EMT_ORD,
            FLX_EMT_TYP,
            FLX_TRT_DTD, 
            PRS_ORD_NUM,
            REM_TYP_AFF,
            ORG_CLE_NUM
	    FROM 
			sampER_PRS_F prs
            JOIN sampER_PHA_F pha USING(
                            DCT_ORD_NUM,
                            FLX_DIS_DTD,
                            FLX_EMT_NUM, 
                            FLX_EMT_ORD,
                            FLX_EMT_TYP,
                            FLX_TRT_DTD, 
                            PRS_ORD_NUM,
                            REM_TYP_AFF,
                            ORG_CLE_NUM
                            )
        WHERE prs.pfs_exe_num IS NOT NULL /* On veut connaître le pharmacien */ 
            AND pha.pha_prs_c13 IS NOT NULL /* Un médicament doit être renseigné */ 
        );
	disconnect from oracle ; 
QUIT;

/* On concatène les deux tables */ 

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.select_fields AS 
	SELECT * from connection to Oracle (
	   	SELECT * FROM PRS_UCD
        UNION ALL 
        SELECT * FROM PRS_PHA
        );
	disconnect from oracle ; 
QUIT;

/* Puis il faut faire les jointures nécessaires avec les tables PERSON_IDENTIFIERS, 
CARE_SITE ET DRUG. A ce stade on garde toujours les clés de jointure du DCIR */

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.join_person_care_site_drug AS 
	SELECT * from connection to Oracle (
	   	SELECT
            sf.*,
			cs.care_site_id AS hospital_id,
            COALESCE(d.drug_id, sf.drug_source_value) AS drug_id
        FROM 
            select_fields sf 
            JOIN PERSON_IDENTIFIERS pi ON pi.ben_nir_psa = sf.ben_nir_psa AND pi.ben_rng_gem = sf.ben_rng_gem 
            LEFT JOIN CARE_SITE cs ON sf.hospital_source_value = SUBSTR(cs.care_site_registration_number, 1, 8) AND sf.collection_date BETWEEN cs.validity_start_date AND cs.validity_end_date
            LEFT JOIN DRUG d ON d.drug_id = sf.drug_source_value
        );
	disconnect from oracle ; 
QUIT;

/* Enfin, on prend en compte les régularisations dans les tables. Clés de groupage : ben_nir_psa, ben_rng_gem, etb_exe_fin, etb_pre_fin, exe_soi_dtd, exe_soi_amd, exe_soi_dtf, prs_nat_ref, pfs_pre_num , org_cle_new 
Cet ensemble de clés définit une visite dans la table ER_PRS_F. Pour calculer les quantités par médicament, il faut grouper en olus sur le code CIP13 */

/* On calcule d'abord un id pour la visite */ 

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.compute_visit_id AS 
	SELECT * from connection to Oracle (
	   	SELECT
            RAWTOHEX(STANDARD_HASH(ben_nir_psa || 
                ben_rng_gem || 
                prescription_date || 
                collection_date || 
                COALESCE(pharmacist_id, '') || 
                COALESCE(prescriptor_id, '') || 
                COALESCE(hospital_id, '') || 
                exe_soi_amd || 
                COALESCE(exe_soi_dtf,collection_date) ||
                prs_nat_ref ||
                org_cle_new ||
                COALESCE(etb_pre_fin, ''), 'SHA512')) AS visit_id,
            ben_nir_psa,
            ben_rng_gem,
            prescription_date,
            collection_date,
            pharmacist_id,
            prescriptor_id,
            hospital_id,
            drug_id,
            quantity_source_value
        FROM 
            join_person_care_site_drug
     
            
        );
	disconnect from oracle ; 
QUIT;

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.drug_consumption AS 
	SELECT * from connection to Oracle (
	   	SELECT
            visit_id,
            ben_nir_psa,
            ben_rng_gem,
            prescription_date,
            collection_date,
            pharmacist_id,
            prescriptor_id,
            hospital_id,
            drug_id,
            SUM(quantity_source_value) AS quantity
        FROM 
            compute_visit_id 
        GROUP BY 
            visit_id,
            ben_nir_psa,
            ben_rng_gem,
            prescription_date,
            collection_date,
            pharmacist_id,
            prescriptor_id,
            hospital_id,
            drug_id
        );
	disconnect from oracle ; 
QUIT;

/* Suppression des tables intermédiaires */ 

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
        DROP TABLE sampER_PHA_F
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE sampER_UCD_F
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE PRS_UCD
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE PRS_PHA
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE select_fields
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE join_person_care_site_drug

    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE compute_visit_id
    ) by oracle;
    disconnect from oracle;
quit;


data drug_consumption; set orauser.drug_consumption;run;


proc sql noprint;
    select name into :var_list separated by ' '
    from dictionary.columns
    where libname='WORK' and memname='PROVIDER_LOCATION_DATES';
quit;

%put &var_list;

/*on génère la liste des variables de la table provider afin de la dupliquer et lui donner deux préfixes différents : pharm et presc, afin de pouvoir
distinguer pharmaricen et médecin prescripteur dans la table drug_consumption*/

%let var_list = PFS_PFS_NUM PRACTICE_ID STA_PFS_NUM SEX BIRTH_YEAR SPECIALTY OVERBILLING 
ACTIVITY_TYPE DTE_ANN_TRT DTE_MOI_FIN PRACTICE_END pract_start_date activity_start_date 
zip_code LOCATION_ID ADDRESS CITY DEPARTMENT_CODE COUNTY_CODE VALIDITY_START_DATE 
VALIDITY_END_DATE ordre   
  practice_id_str;

%macro rename_provider(prefix=);
    data provider_location_&prefix.;
        set provider_location_dates(
            rename=(
                %local i var;
                %let i=1;
                %do %while(%scan(&var_list,&i) ne );
                    %let var=%scan(&var_list,&i);
                    &var = &prefix._&var
                    %let i=%eval(&i+1);
                %end;
            )
        );
    run;
%mend;

%rename_provider(prefix=pharm);

%rename_provider(prefix=presc);

/* première fusion pour intégrer l'information liée au pharmacien*/
proc sql;
    create table drug_consumption_pharm as
    select a.*, b.*
    from drug_consumption a
    left join provider_location_pharm b
        on a.pharmacist_id = b.pharm_PFS_PFS_NUM
       and a.collection_date between b.pharm_VALIDITY_START_DATE and b.pharm_VALIDITY_END_DATE;
quit;

/* deuxième fusion pour intégrer l'information liée au prescripteur*/
proc sql;
    create table drug_consumption_final as
    select a.*, b.*
    from drug_consumption_pharm a
    left join provider_location_presc b
        on a.prescriptor_id = b.presc_PFS_PFS_NUM
       and a.prescription_date between b.presc_VALIDITY_START_DATE and b.presc_VALIDITY_END_DATE;
quit;


    
    /* Formatage au format YYYY-MM-DD (identique à location.txt généré dans Python pour obtenir des hash identiques) */

    data orauser.drug_consumption; set drug_consumption_final; 
    validity_start_date_formaph = put(year(datepart(pharm_validity_start_date)), 4.) || '-' ||
                                   put(month(datepart(pharm_validity_start_date)), z2.) || '-' ||
                                   put(day(datepart(pharm_validity_start_date)), z2.);
    
    validity_end_date_formaph = put(year(datepart(pharm_validity_end_date)), 4.) || '-' ||
                                 put(month(datepart(pharm_validity_end_date)), z2.) || '-' ||
                                 put(day(datepart(pharm_validity_end_date)), z2.);
    
    /* Concaténation des trois éléments (identique à Python) */
    practice_id_str_ph = strip(physician_id) || 
                         strip(validity_start_date_formaph) || 
                         strip(validity_end_date_formaph);
    
    /* Calcul du hachage SHA-256 */
    practice_id_ph = lowcase(put(sha256(practice_id_str_ph), $hex64.));


	validity_start_date_formapr = put(year(datepart(presc_validity_start_date)), 4.) || '-' ||
                                   put(month(datepart(presc_validity_start_date)), z2.) || '-' ||
                                   put(day(datepart(presc_validity_start_date)), z2.);
    
    validity_end_date_formapr = put(year(datepart(presc_validity_end_date)), 4.) || '-' ||
                                 put(month(datepart(presc_validity_end_date)), z2.) || '-' ||
                                 put(day(datepart(presc_validity_end_date)), z2.);
    
    /* Concaténation des trois éléments (identique à Python) */
    practice_id_str_pr = strip(physician_id) || 
                         strip(validity_start_date_formapr) || 
                         strip(validity_end_date_formapr);
    
    /* Calcul du hachage SHA-256 */
    practice_id_pr = lowcase(put(sha256(practice_id_str_pr), $hex64.));
	run;

