%let DEBUT = 20160101; /*Date de D�but de Soins sous la forme AAAAMMJJ, conserver le nom de la variable **/
%let FIN = 20231231; /*Date de Fin de Soins sous la forme AAAAMMJJ, conserver le nom de la variable. **/

/* Paramètres pour la macro magic_loop - NE PAS MODIFIER */ 
%LET BORNE = 1; /* 1 : Oui 0 : Non.  Indique si on a une Date de fin soins en param�tre de la requete. Si 0 La date de fin de soins sera celle du derni�r  mois dispo**/
%LET NBFLUX = 0; /* Indique le Nombre de mois de Flux prix en compte apr�s Date de Fin de Soins  Modification du Param�tre non n�c�ssaire si si BORNE=0 **/

/* Étape 1 */ 
/* Récupérer les mois et années des localisations */ 
/* Créer les clés de jointure */ 

/* Étape 2 */ 
/* Récupérer l'identifiant de localisation correspondant à la date et au code de la CNAM */ 

/* Si on fonctionne à partir d'un échantillon, on doit s'assurer que la bibliothèque sample est bien déclarée */

%let chemin_sample = %sysget(HOME)/sasdata/sasdata1/sample;
LIBNAME sample "&chemin_sample";

/* Les échantillons sont stockés dans des tables SAS */
/* La généralisation en vue impose de stocker dans ORAUSER le temps de la création pour la réplicabilité (il faut requêter des tables ORACLE)*/ 

/* Ici, on a besoin de la table ER_PRS_F, on la copie donc dans ORAUSER */ 

data orauser.sampER_PRS_F;
    set sample.ER_PRS_F;
run;

/* Récupérer les mois et années de localisation */ 
/* Pour traiter cette table, il vaudrait mieux utiliser la magic_loop*/ 
    PROC SQL;    
    %connectora;
	CREATE TABLE ORAUSER.location_data AS 
	SELECT * from connection to Oracle (
	   	SELECT   
	        ben_nir_psa, 
            ben_rng_gem,
            prs.flx_trt_dtd,
            EXTRACT(YEAR FROM prs.flx_trt_dtd) AS location_year,
            EXTRACT(MONTH FROM prs.flx_trt_dtd) AS location_month,
            CASE
                WHEN ben_res_dpt = '209' 
            	    THEN SUBSTR(ben_res_dpt,1,2)||ben_res_com  
             /*DOM for MSA*/
                WHEN org_cle_new='02A' and SUBSTR(ben_res_dpt,1,2)='97' 
            	    THEN SUBSTR(ben_res_dpt,1,2)||ben_res_com
            /*DOM for RSI*/
                WHEN org_cle_new='03A' and SUBSTR(ben_res_dpt,1,2)='97' 
    	            THEN ben_res_dpt||SUBSTR(ben_res_com,2,2) 
            /*General case*/
                ELSE SUBSTR(ben_res_dpt,2,2)||ben_res_com
            END city_zip_code
	    FROM 
			sampER_PRS_F prs 
        JOIN PERSON_IDENTIFIERS USING(ben_nir_psa,ben_rng_gem) 
        WHERE ben_res_dpt != '999' );
    disconnect from oracle ; 
    QUIT;


/* Ici on effectuerait la jointure avec la table LOCATION pour récupérer l'ID correspondant à flx_trt_dtd, en attendant, on met location_id à 0 */ 

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.with_location_id AS 
	SELECT * from connection to Oracle (
	   	SELECT   
	        ld.ben_nir_psa, 
            ld.ben_rng_gem,
            ld.location_year,
            ld.location_month,
            l.location_id, /* ID vide pour le moment */ 
            ld.city_zip_code,/*à remplacer par location_id */ 
            ld.flx_trt_dtd /*on garde la date pour prendre la dernière localisation dans le mois */ 
	    FROM 
			location_data ld 
        LEFT JOIN LOCATION l ON ld.city_zip_code = l.zip_code and flx_trt_dtd BETWEEN l.validity_start_date AND l.validity_end_date
	);
disconnect from oracle ; 
QUIT;

/* Récupérer les mois et années de début et fin en groupant par localisation */ 

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.location_grouped AS 
	SELECT * from connection to Oracle (
	   	SELECT   
	        ben_nir_psa, 
            ben_rng_gem,
            location_year,
            location_month,
            location_id, /* ID vide pour le moment */ 
            city_zip_code, /*à remplacer par location_id */ 
            flx_trt_dtd
	    FROM 
			with_location_id wli
        GROUP BY 
            ben_nir_psa, 
            ben_rng_gem,
            location_year,
            location_month,
            location_id,
            city_zip_code,
            flx_trt_dtd
	);
	
disconnect from oracle ; 
QUIT;

/* On repère la localisation précédente pour un mois et une année donnée, ce qui permet de créer un id correspondant à la période passée dans un lieu */ 
/* Dans un premier temps, on sélectionne le dernier changement du mois repéré. */ 
proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.location_changes AS 
	SELECT * from connection to Oracle (
        WITH add_row_number AS (
            SELECT 
                ben_nir_psa,
                ben_rng_gem,
                location_year, 
                location_month,
                city_zip_code,
                location_id,
                flx_trt_dtd,
                ROW_NUMBER() OVER(PARTITION by ben_nir_psa, ben_rng_gem, location_year, location_month 
                        ORDER BY flx_trt_dtd ASC) AS rn /* On donne un id incrémental aux lignes */
            FROM 
                location_grouped lg
        ),
        last_change_of_month AS (
            SELECT 
                *
            FROM add_row_number
            WHERE rn = 1
        )
/* On repère les localisations précédentes */ 

        SELECT 
            ben_nir_psa,
            ben_rng_gem,
            location_year, 
            location_month,
            city_zip_code,
            location_id,
            LAG(city_zip_code) OVER (PARTITION BY ben_nir_psa,
                ben_rng_gem ORDER BY location_year ASC, location_month ASC, flx_trt_dtd DESC) AS prev_location /* On repère la localisation précédemment enregistrée 
                    Ici, on utilise zip_code, mais dans la version finale, on devra utiliser location_id*/
        FROM 
            last_change_of_month);

disconnect from oracle ; 
QUIT;

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.change_flag AS 
    SELECT * from connection to Oracle (
            SELECT 
                ben_nir_psa,
                ben_rng_gem, 
                location_year,
                location_month,
                city_zip_code,
                location_id,
                prev_location,
                CASE 
                    WHEN city_zip_code = prev_location THEN 0
                    ELSE 1 /* Si on observe un changement des de localisation, on met un tag à 1, 0 sinon. */
                END AS location_change_flag
            FROM 
                location_changes
        );
disconnect from oracle ; 
QUIT;

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.compute_ids AS 
    SELECT * from connection to Oracle (
        SELECT 
            ben_nir_psa,
            ben_rng_gem,
            location_year,
            location_month,
            city_zip_code, 
            location_id,
            SUM(location_change_flag) OVER (PARTITION BY ben_nir_psa, ben_rng_gem ORDER BY location_year, location_month) AS id /* On crée un identifiant incrémental 
            correspondant à la période passée dans un lieu */ 
        FROM 
            change_flag
        );
disconnect from oracle ; 
QUIT;

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.location_era_ids AS 
    SELECT * from connection to Oracle (
        SELECT 
            ben_nir_psa,
            ben_rng_gem,
            location_year,
            location_month,
            city_zip_code, 
            id,
            location_id
        FROM 
            compute_ids
        GROUP BY
            ben_nir_psa,
            ben_rng_gem,
            location_year,
            location_month,
            city_zip_code, 
            id,
            location_id
        ORDER BY 
            ben_nir_psa,
            ben_rng_gem,
            location_year,
            location_month,
            city_zip_code, 
            id,
            location_id


	);
disconnect from oracle ; 
QUIT;

/* Dates de début et de fin de la localisation */

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.start_end_dates AS 
	SELECT * from connection to Oracle (
	   	SELECT   
            ben_nir_psa,
            ben_rng_gem,
            location_year,
            location_month,
            city_zip_code,
            id,
            location_id,
            MIN(location_year) KEEP (DENSE_RANK FIRST 
                ORDER BY id, location_year, location_month) 
                OVER (PARTITION BY ben_nir_psa, ben_rng_gem, id) AS location_start_year,
            MIN(location_month) KEEP (DENSE_RANK FIRST 
                ORDER BY id, location_year, location_month) 
                OVER (PARTITION BY ben_nir_psa, ben_rng_gem, id) AS location_start_month,
            LAST_VALUE(location_year) OVER (
                PARTITION BY ben_nir_psa, ben_rng_gem, id ORDER BY location_year 
                ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS location_end_year,
            LAST_VALUE(location_month) OVER (
                PARTITION BY ben_nir_psa, ben_rng_gem, id ORDER BY location_year, location_month 
                ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS location_end_month   
	    FROM 
			location_era_ids
	);
	
disconnect from oracle ; 
QUIT;

/* Table finale location_era */

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.location_era AS 
	SELECT * from connection to Oracle (
	   	SELECT 
            DISTINCT
            ben_nir_psa,
            ben_rng_gem,
            location_id,
            location_start_year,
            location_start_month,
            location_end_year,
            location_end_month,
            city_zip_code /* on remplacera par location_id */
	    FROM 
			start_end_dates
	);
	
disconnect from oracle ; 
QUIT;

    /* On supprime les tables intermédiaires */ 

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
        DROP TABLE location_data
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE with_location_id
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE location_grouped
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE location_era_ids
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE start_end_dates
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE location_changes
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE compute_ids
    ) by oracle;
    disconnect from oracle;
quit;

proc sql;
    %connectora
    execute (
        DROP TABLE change_flag
    ) by oracle;
    disconnect from oracle;
quit;
