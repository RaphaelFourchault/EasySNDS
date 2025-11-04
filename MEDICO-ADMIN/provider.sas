data work._spe (keep=specialty libelle libelle_SNI);

    /* Données provenant de IR_SPE_V */
    set oraval.IR_SPE_V (rename=(pfs_spe_cod=specialty
                                 PFS_SPE_LIB=libelle
                                 SPE_LIB_SNI=libelle_SNI));
run;

data work._act  
(keep=specialty libelle libelle_SNI);
    /* Données provenant de IR_ACT_V */
    set oraval.IR_ACT_V (rename=(pfs_act_nat=specialty
                                 ACT_NAT_LIB=libelle
                                 SPE_LIB_SNI=libelle_SNI));
run;

data work.specialty_all;
    set work._spe work._act;
    /* On garde uniquement les lignes avec un code valide */
    if not missing(specialty);
run;

proc sort data=specialty_all; by specialty;
run;

data WORK.specialty_all;
    set WORK.specialty_all;
    if _N_=1 then delete;
run;

data WORK.specialty_all;
    set WORK.specialty_all;
    if _N_=90 then delete;
run;


data work.specialty_fmt;
    set work.specialty_all;
    length fmtname $32 start 8 label $200;
    fmtname = 'specialty_fmt';
    start   = specialty;
    label   = strip(libelle);
    keep fmtname start label;
run;

proc sort data=work.specialty_fmt nodupkey;
    by start;
run;

proc format cntlin=work.specialty_fmt;
run;

proc freq data=work.specialty_all;
    tables specialty;
    format specialty specialty_fmt.;
run;

data work.specialty_fmt_oracle;
    set work.specialty_fmt;
    rename start = specialty_code;
run;

data orauser.specialty_fmt;
    set work.specialty_fmt_oracle;
run;
proc delete data=orauser.specialty_fmt;run;
data orauser.specialty_fmt; set specialty_fmt_oracle;run;

proc format cntlin=orauser.specialty_fmt;
run;




proc sql;
    %connectora;
    create table work.provider as
    select *
    from connection to oracle (
        /* Étape 1 : identifier la date la plus récente pour chaque praticien */
        with derniere_ligne as (
            select
                pfs_pfs_num,
                max(to_date(dte_ann_trt ||dte_moi_fin, 'YYYYMM')) as practice_end
            from da_pra_r
            where exc_fin_mtf = '0'
            group by pfs_pfs_num
        )
        /* Étape 2 : récupérer les variables associées à cette date */
        select
            b.pfs_pfs_num          as practice_id,
            b.pfs_pfs_num,
            b.sta_pfs_num,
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
        where b.exc_fin_mtf = '0'
    );
    disconnect from oracle;
quit;

proc sql; select count (distinct pfs_pfs_num) from provider;run;/*1226643*/
proc sql; select count (distinct pfs_pfs_num) from orauser.da_pra_r;run;/*1444623*/

/* tests sur location*/
data codpost; set orauser.location; if address ne '' then delete;
run;
data codcomm; set orauser.location; if zip_code ne '68224' then delete;
run;
 
/*verif pract retraités dès le début dans da pra r*/
data da_pra_r; set orauser.da_pra_r; by pfs_pfs_num dte_ann_trt dte_moi_fin;
  retain ordre;

    if first.pfs_pfs_num then ordre = 1;
    else ordre + 1;
run;


data provider; set provider; 
    dept_code = substr(postal_code, 1, 2);
    zip_code = cats(dept_code, commune);
run;
data location; set orauser.location;run;
data location_ok; set location; if address ne '' then delete;run;
proc sql; select count (distinct zip_code) from location_ok;run;
proc sort data=location_ok out=location_nodoublons nodupkey dupout=doublons;
   by  zip_code;
run;

proc sql; create table locationverif as select * from location_ok
where zip_code in (select zip_code from doublons) order by zip_code;quit;


data provider;
    set provider;
    pract_start_date = input(practice_start, yymmdd8.);
    format pract_start_date yymmdd10.;
	activity_start_date = input(activity_start, yymmdd8.);
    format activity_start_date yymmdd10.;
run;

proc sql; select count (distinct pfs_pfs_num) from provider;quit;
/* Étape 1 – Jointure brute sur le code postal */
proc sql;
    create table work.provider_location_raw as
    select
        a.pfs_pfs_num,
        a.practice_id,
        a.sta_pfs_num,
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


data work.provider_location_dates;
    set work.provider_location_raw;
    by pfs_pfs_num validity_start_date validity_end_date;
    retain ordre;
    if first.pfs_pfs_num then ordre = 1;
    else ordre + 1;
run;


data pfs_multi; set provider_location_dates; if ordre>1 then output;
run;
data pfs_multi3; set provider_location_dates; if ordre>2 then output;
run;
proc sql;
    create table work.lignes_multi as
    select a.*
    from work.provider_location_dates  a
    where pfs_pfs_num in (select pfs_pfs_num from pfs_multi)
      
    order by a.pfs_pfs_num, a.ordre;
quit;

data provider_location_dates; set provider_location_dates;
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
    practice_id_str = strip(pfs_pfs_num) || 
                         strip(validity_start_date_formatted) || 
                         strip(validity_end_date_formatted);
    
    /* Calcul du hachage SHA-256 */
    practice_id = lowcase(put(sha256(practice_id_str), $hex64.));
	run;


data work.specialty_fmt;
    set orauser.specialty_fmt;
run;

proc format cntlin=work.specialty_fmt;
run;

proc sql;
    create table work.provider_location_dates_fmt as
    select *,
           put(input(specialty, 8.), specialty_fmt.) as specialty_label
    from provider_location_dates;
quit;
