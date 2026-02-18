%let DEBUT = 20230101; /*Date de début de la fenêtre temporelle observée sous la forme AAAAMMJJ, conserver le nom de la variable **/
%let FIN = 20230101; /*Date de fin de la fenêtre temporelle observée sous la forme AAAAMMJJ, conserver le nom de la variable. **/

/* Paramètres pour la macro magic_loop - NE PAS MODIFIER */ 
%LET BORNE = 1; /* 1 : Oui 0 : Non.  Indique si on a une Date de fin soins en paramtre de la requete. Si 0 La date de fin de soins sera celle du dernir  mois dispo**/
%LET NBFLUX = 0; /* Indique le Nombre de mois de Flux prix en compte aprs Date de Fin de Soins  Modification du Paramtre non ncssaire si si BORNE=0 **/


/* Récupérer les mois et années de localisation de chaque bénéficiaire, ne pas modifier work.conso et t1 (règles magic loop)*/
%MACRO MA_REQUETE;
PROC SQL;
    CREATE TABLE WORK.CONSO AS 
    SELECT DISTINCT
        T1.ben_nir_psa,
        T1.ben_rng_gem,
        T1.flx_trt_dtd,
       CASE
            WHEN ben_res_dpt = '209'
                 THEN cats(substr(ben_res_dpt,1,2), ben_res_com)
            WHEN org_cle_new='02A' AND substr(ben_res_dpt,1,2)='97'
                 THEN cats(substr(ben_res_dpt,1,2), ben_res_com)
            WHEN org_cle_new='03A' AND substr(ben_res_dpt,1,2)='97'
                 THEN cats(ben_res_dpt, substr(ben_res_com,2,2))
            ELSE cats(substr(ben_res_dpt,2,2), ben_res_com)
        END AS city_zip_code
    FROM ORAVUE.ER_PRS_F T1 
JOIN oravue.ir_ben_r ir on t1.ben_nir_psa=ir.ben_nir_psa and 
t1.ben_rng_gem=ir.ben_rng_gem
    WHERE
        T1.ben_res_dpt ne '999'
        AND T1.FLX_DIS_DTD = &DFLUX
        AND (T1.EXE_SOI_DTD BETWEEN &DEBSOIN AND &FINSOIN)
;
QUIT;
%MEND MA_REQUETE; 
%m_magic_loop;

/*on décompose la variable de date en mois et année qui serviront à l'aggrégation*/
proc sql;  drop table ORAUSER.location_data;
	CREATE TABLE ORAUSER.location_data (bulkload=yes) as 
	   	SELECT distinct
ben_nir_psa,
ben_rng_gem,
flx_trt_dtd,
year(datepart(flx_trt_dtd)) as location_year,
month(datepart(flx_trt_dtd)) as location_month,
city_zip_code
from work.compil_conso;quit;


/* Ici on effectue la jointure avec la table LOCATION pour récupérer l'ID correspondant à flx_trt_dtd, en attendant, on met location_id à 0 */ 

proc sql; 
    %connectora;drop table orauser.with_location_id;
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
        left JOIN LOCATION l ON ld.city_zip_code = l.zip_code and ld.flx_trt_dtd BETWEEN l.validity_start_date AND l.validity_end_date
where l.address IS NULL	);
disconnect from oracle ; 
QUIT;

/* Récupérer les mois et années de début et fin en groupant par localisation */ 

proc sql; 
    %connectora; drop table ORAUSER.location_grouped;
	CREATE TABLE ORAUSER.location_grouped AS 
	SELECT * from connection to Oracle (
	   	SELECT   
	        ben_nir_psa, 
            ben_rng_gem,
            location_year,
            location_month,
            location_id, 
            flx_trt_dtd
	    FROM 
			with_location_id wli
        GROUP BY 
            ben_nir_psa, 
            ben_rng_gem,
            location_year,
            location_month,
            location_id,
            flx_trt_dtd
	);
	
disconnect from oracle ; 
QUIT;

/* On repère la localisation précédente pour un mois et une année donnée, ce qui permet de créer un id correspondant à la période passée dans un lieu */ 
/* Dans un premier temps, on sélectionne le dernier changement du mois repéré. */
 
proc sql; 
    %connectora; drop table  ORAUSER.location_changes ;
	CREATE TABLE ORAUSER.location_changes AS 
	SELECT * from connection to Oracle (
        WITH add_row_number AS (
            SELECT 
                ben_nir_psa,
                ben_rng_gem,
                location_year, 
                location_month,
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
            location_id,
            LAG(location_id) OVER (PARTITION BY ben_nir_psa,
                ben_rng_gem ORDER BY location_year ASC, location_month ASC, flx_trt_dtd DESC) AS prev_location /* On repère la localisation précédemment enregistrée */
        FROM 
            last_change_of_month);

disconnect from oracle ; 
QUIT;


proc sql; 
    %connectora; drop table ORAUSER.change_flag;
	CREATE TABLE ORAUSER.change_flag AS 
    SELECT * from connection to Oracle (
            SELECT 
                ben_nir_psa,
                ben_rng_gem, 
                location_year,
                location_month,
                location_id,
                prev_location,
                CASE 
                    WHEN location_id = prev_location THEN 0
                    ELSE 1 /* Si on observe un changement des de localisation, on met un tag à 1, 0 sinon. */
                END AS location_change_flag
            FROM 
                location_changes
        );
disconnect from oracle ; 
QUIT;


proc sql; 
    %connectora; drop table ORAUSER.compute_ids;
	CREATE TABLE ORAUSER.compute_ids AS 
    SELECT * from connection to Oracle (
        SELECT 
            ben_nir_psa,
            ben_rng_gem,
            location_year,
            location_month, 
            location_id,
            SUM(location_change_flag) OVER (PARTITION BY ben_nir_psa, ben_rng_gem ORDER BY location_year, location_month) AS id /* On crée un identifiant incrémental 
            correspondant à la période passée dans un lieu */ 
        FROM 
            change_flag
        );
disconnect from oracle ; 
QUIT;

proc sql; 
    %connectora; drop table ORAUSER.location_era_ids ;
	CREATE TABLE ORAUSER.location_era_ids AS 
    SELECT * from connection to Oracle (
        SELECT 
            ben_nir_psa,
            ben_rng_gem,
            location_year,
            location_month, 
            id,
            location_id
        FROM 
            compute_ids
        GROUP BY
            ben_nir_psa,
            ben_rng_gem,
            location_year,
            location_month, 
            id,
            location_id
        ORDER BY 
            ben_nir_psa,
            ben_rng_gem,
            location_year,
            location_month, 
            id,
            location_id
	);
disconnect from oracle ; 
QUIT;

/* Dates de début et de fin de la localisation */

proc sql; 
    %connectora; drop table ORAUSER.start_end_dates;
	CREATE TABLE ORAUSER.start_end_dates AS 
	SELECT * from connection to Oracle (
	   	SELECT   
            ben_nir_psa,
            ben_rng_gem,
            location_year,
            location_month,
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
    %connectora; drop table ORAUSER.location_era;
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
            location_end_month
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