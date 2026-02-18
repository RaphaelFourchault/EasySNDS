/*nettoyage de la table location à ne faire tourner qu'une fois*/

proc sort data=orauser.location
          out=work.location_sorted;where address is missing;
    by zip_code city validity_end_date descending validity_start_date ;
run;

data work.location_clean
     work.location_deleted;
    set work.location_sorted;
    by zip_code city validity_end_date;

    if first.validity_end_date then
        output work.location_clean;      /* ligne conservée */
    else
        output work.location_deleted;    /* lignes supprimées */
run;
/*fin du nettoyage de location*/

proc sql; drop table orauser.death;
    create table orauser.death as
    select
        A.ben_nir_psa            as ben_nir_psa,
        A.ben_rng_gem            as ben_rng_gem,
        B.ben_dcd_dte            as date_of_death,
        B.dcd_cim_cod            as cause_of_death,

        /* Code postal du décès */
        case
            /* Corse */
            when B.dcd_dpt_cod = '201'
                then cats('2A', B.dcd_com_cod)

            when B.dcd_dpt_cod = '202'
                then cats('2B', B.dcd_com_cod)

            /* DOM */
            when B.dcd_dpt_cod in ('971','972','973','974','975','976', '977','978')
                then cats(
                    B.dcd_dpt_cod,
                    substr(B.dcd_com_cod, 2, 2)
                )

            /* Métropole avec zéro initial */
            when substr(B.dcd_dpt_cod, 1, 1) = '0'
                then cats(
                    substr(B.dcd_dpt_cod, 2, 2),
                    B.dcd_com_cod
                )

            /* Cas de secours (au cas où) */
            else cats(B.dcd_dpt_cod, B.dcd_com_cod)

        end as zip_code length=5

    from oravue.ki_cci_r as B
    join oravue.ir_ben_r as A
      on B.ben_idt_ano = A.ben_idt_ano 
    ;
quit;


proc sql; 
create table death_ok as select * from orauser.death d 
left join orauser.location_clean l on 
d.zip_code=l.zip_code and 
l.validity_start_date lt d.date_of_death le l.validity_end_date 
where address is missing ;quit;

proc delete data=orauser.death_pb;run;
data work.death_clean
     orauser.death_pb;
    set work.death_ok;

    if location_id  = '' then
        output orauser.death_pb;      /* ligne conservée */
    else
        output work.death_clean;    /* lignes supprimées */
run;


proc sql; 
create table death_pb2 as select * from orauser.death_pb d 
left join orauser.location_clean l on 
d.zip_code=l.zip_code  ;quit;


data pb; set death_ok; if location_id  = '' then output;run;

proc sql; create table perdu as select * from orauser.location_clean where zip_code
in select zip_code from pb ;quit;


proc sort data=death_ok; by location_id;run;

data test; set orauser.location_clean; if zip_code='59540' then output;run;
data test; set orauser.location; if zip_code='14697' then output;run;
