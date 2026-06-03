
proc sql;
    %connectora;
    create table work.provider as
    select *
    from connection to oracle (
        /* Étape 1 : identifier la date la plus récente pour chaque PS */
        with derniere_ligne as (
            select
                pfs_pfs_num,
                max(to_date(dte_ann_trt ||dte_moi_fin, 'YYYYMM')) as practice_end

            from da_pra_r
            where exc_fin_mtf = '0'
            group by pfs_pfs_num
        )
        /* Étape 2 : récupérer toutes les variables décrivant la situation du PS à cette date */
        select
            b.pfs_pfs_num          as provider_practice,
            b.act_cab_cod 		   as main_practice,
            b.sta_pfs_num		   as provider,         /*numero identifiant du PS*/
            b.ipp_sex_cod          as sex,
            b.ipp_ann_nai          as birth_year,
            b.pfs_cod_pos          as postal_code,
            b.pfs_exc_com          as commune,
            b.pfs_pra_spe          as specialty,
            b.exc_eff_dsd          as practice_start,
            b.pfs_acp_dsd          as activity_start,
            b.pra_idp_ddp          as overbilling,
            b.exc_exc_nat          as activity_type,
			b.dte_ann_trt,
			b.dte_moi_fin,
            d.practice_end
        from da_pra_r b
        join derniere_ligne d
          on b.pfs_pfs_num = d.pfs_pfs_num
         and to_date(b.dte_ann_trt || b.dte_moi_fin, 'YYYYMM') = d.practice_end
        where b.exc_fin_mtf = '0' and 


		sta_pfs_num in ('A09336084','A52337871',
'A42488733',
'A42488732',
'A90485737',
'A86335157',
'A86335150')
    );
    disconnect from oracle;
quit;

 

/*on crée le code commune INSEE à partir du code postal et d'un code commune à trois chiffres*/
data provider; set provider; 
    dept_code = substr(postal_code, 1, 2);
    zip_code = cats(dept_code, commune);
run;

/*on ramène LOCATION dans la work*/
data location; set orauser.location;run;

/*on ajuste les formats de date pour travailler avec la table issue de python*/
data provider;
    set provider;
    pract_start_date = input(practice_start, yymmdd8.);
    format pract_start_date yymmdd10.;
	activity_start_date = input(activity_start, yymmdd8.);
    format activity_start_date yymmdd10.;
run;

/* Étape 1 – Jointure brute sur le code postal */
proc sql;
    create table work.provider_location_raw as
    select
        a.provider_practice,
        a.main_practice,
        a.provider,
        a.sex,
        a.birth_year,
        a.specialty,
        a.overbilling,
        a.activity_type,
        a.dte_ann_trt,
        a.dte_moi_fin,
        a.practice_end,
        a.pract_start_date,
        a.activity_start_date,
        a.zip_code,
        /* Variables de la table location */
        b.location_id,
        b.address,
        b.city,
        b.department_code,
        b.county_code,
        b.validity_start_date,
        b.validity_end_date
    from work.provider as a
    inner join work.location as b
        on a.zip_code = b.zip_code where address=''
    order by a.pfs_pfs_num, b.validity_start_date;
quit;

/* Étape 2 – Calcul des bornes d’intersection et filtrage des chevauchements */
proc sort data =  work.provider_location_raw;
    by pfs_pfs_num validity_start_date validity_end_date;run;

/*on utilise la fonction retain de SAS : la table vient d'être triée par cabinet et les éventuels
	changements administratifs de communes sont triés chronologiquement, il suffit donc de les numéroter */

data work.provider_location_dates;
    set work.provider_location_raw;
    by pfs_pfs_num validity_start_date validity_end_date;
    retain ordre;
    if first.pfs_pfs_num then ordre = 1;
    else ordre + 1;
run;


/* on ajoute les dates au format string similaire au format trouvé dans le fichier location.txt afin d'obtenir le même hash*/
data provider_location_dates; set provider_location_dates;
    
    /* Formatage au format YYYY-MM-DD (identique à Python) */
    validity_start_date_formatted = put(year(datepart(validity_start_date)), 4.) || '-' ||
                                   put(month(datepart(validity_start_date)), z2.) || '-' ||
                                   put(day(datepart(validity_start_date)), z2.);

    
    validity_end_date_formatted = put(year(datepart(validity_end_date)), 4.) || '-' ||
                                 put(month(datepart(validity_end_date)), z2.) || '-' ||
                                 put(day(datepart(validity_end_date)), z2.);
    
    /* Concaténation des trois éléments (identique à Python) */
    practice_id_str = strip(provider_practice) || 
                         strip(validity_start_date_formatted) || 
                         strip(validity_end_date_formatted);
    
    /* Calcul du hachage SHA-256 */
    provider_practice_id = lowcase(put(sha256(practice_id_str), $hex64.));
	run;
/*on stocke cette table finale dans orauser */

data orauser.provider (drop= 
dte_ann_trt
dte_moi_fin
address
department_code
county_code
ordre
validity_start_date_formatted
validity_end_date_formatted
practice_id_str
city
); 
set provider_location_dates; run;


%let chemin_sample = %sysget(HOME)/sasdata/REPESNDS;
LIBNAME sample "&chemin_sample";
data sample.provider; set provider; run;
