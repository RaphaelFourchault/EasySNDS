%let DEBUT = 20230101; /*Date de Debut de Soins sous la forme AAAAMMJJ, conserver le nom de la variable */
%let FIN = 20231231; /*Date de Fin de Soins sous la forme AAAAMMJJ, conserver le nom de la variable. */

/* ParamÃ¨tres pour la macro magic_loop - NE PAS MODIFIER */ 
%LET BORNE = 1; /* 1 : Oui 0 : Non.  Indique si on a une Date de fin soins en parametre de la requete. Si 0 La date de fin de soins sera celle du dernier  mois dispo*/
%LET NBFLUX = 0; /* Indique le Nombre de mois de Flux prix en compte apres Date de Fin de Soins  Modification du Parametre non necessaire si si BORNE=0 */

/* AnnÃ©es pour le traitement  des tables PMSI */
%let annee_debut = %substr(&DEBUT, 3, 2);
%let annee_fin = %substr(&FIN, 3, 2);
%macro pmsi_mco;
    proc sql;
        create table orauser.PMSI_MCO as
        %do annee = &annee_debut %to &annee_fin;

            select
                cats(B.eta_num, B.rsa_num)       as hospitalisation_id,
                U.eta_num_geo                    as eta_num_geo,
				case
                when E.sta_eta = "DGF" then 1
                when E.sta_eta = "OQN" then 0
                else .
            end                               as public_ownership,
				E.soc_rai						 as soc_rai,
                C.nir_ano_17                     as ben_nir_psa,
                coalesce(C.rng_nai,'1')          as ben_rng_gem,
                C.exe_soi_dtd                    as hospitalisation_start_date,
                C.exe_soi_dtf                    as hospitalisation_end_date,
                "MCO"                            as hospitalisation_source_value,
                CASE
     WHEN C.exe_soi_dtf = C.exe_soi_dtd
     THEN '1'
     ELSE '2'
END 											 AS hospitalisation_type,

               CASE
    /* AVANT 01/03/2022 */
    WHEN C.exe_soi_dtd < '01MAR2022'd
         AND B.ent_prv = '5'
    THEN '5'

    /* ENTRE 01/03/2022 ET 28/02/2023 */
    WHEN C.exe_soi_dtd >= '01MAR2022'd
         AND C.exe_soi_dtd <= '28FEB2023'd
         AND B.ent_prv = '5'
    THEN '5'

    WHEN C.exe_soi_dtd >= '01MAR2022'd
         AND C.exe_soi_dtd <= '28FEB2023'd
         AND B.ent_prv = 'U'
    THEN '5.1'

    /* A PARTIR DU 01/03/2023 */
    WHEN C.exe_soi_dtd >= '01MAR2023'd
         AND B.stc_urg = '5'
    THEN '5'

    WHEN C.exe_soi_dtd >= '01MAR2023'd
         AND B.stc_urg = 'U'
    THEN '5.1'

    WHEN C.exe_soi_dtd >= '01MAR2023'd
         AND B.stc_urg = 'V'
    THEN '5.2'

    ELSE B.ent_prv
END												 AS admitting_source_value,

                B.dgn_pal                        as main_diagnostic, 
				B.DGN_REL						 as other_diagnostic

            from oravue.T_MCO&annee.B as B
            left join oravue.T_MCO&annee.C as C
                   on B.eta_num = C.eta_num
                  and B.rsa_num = C.rsa_num
            left join (
                select eta_num, rsa_num, eta_num_geo
                from oravue.T_MCO&annee.UM
                where rum_ord_num = 1
            ) as U
                   on B.eta_num = U.eta_num
                  and B.rsa_num = U.rsa_num
			left join oravue.T_MCO&annee.E as E
				   on B.eta_num = E.eta_num

			WHERE 
b.ETA_NUM not in (   
                  
                   '600100093','600100101','620100016','640790150','640797098','750100018','750806226', 
                   '750100356','750802845','750801524','750100067','750100075','750100042','750805228',
                   '750018939','750018988','750100091','750100083','750100109','750833345','750019069',
                   '750803306','750019028','750100125','750801441','750019119','750100166','750100141',
                   '750100182','750100315','750019648','750830945','750008344','750803199','750803447',
                   '750100216','750100208','750833337','750000358','750019168','750809576','750100299',
                   '750041543','750100232','750802258','750803058','750803454','750100273','750801797',
                   '750803371','830100012','830009809','910100015','910100031','910100023','910005529',
                   '920100013','920008059','920100021','920008109','920100039','920100047','920812930',
                   '920008158','920100054','920008208','920100062','920712551','920000122','930100052',
                   '930100037','930018684','930812334','930811294','930100045','930011408','930811237',
                   '930100011','940018021','940100027','940100019','940170087','940005739','940100076',
                   '940100035','940802291','940100043','940019144','940005788','940100050','940802317',
                   '940100068','940005838','950100024','950100016',
                                 
                   '130808231','130809775','130782931',
                   '130806003','130783293','130804305','130790330','130804297','130783236','130796873',
                   '130808520','130799695','130802085','130808256','130806052','130808538','130802101',
                   '130796550','130014558','130784234','130035884','130784259','130796279','130792856',
                   '130017239','130792534','130793698','130792898','130808546','130789175','130780521',
                   '130033996','130018229', 
                                  
                   '690787460','690007422','690007539','690784186','690787429',
                   '690783063','690007364','690787452','690007406','690787486','690784210','690799416',
                   '690784137','690007281','690799366','690784202','690023072','690787577','690784194',
                   '690007380','690784129','690029194','690806054','690029210','690787767','690784178',
                   '690783154','690799358','690787817','690787742','690784152','690784145','690783121',
                   '690787478','690007455','690787494','830100558','830213484') 
AND b.GRG_GHM NOT LIKE '90%' 
AND (b.ENT_MOD<>'0' AND b.SOR_MOD<>'0')
AND b.TYP_GEN_RSA = '0' 
and (c.NIR_RET = '0' and c.NAI_RET = '0' and c.SEX_RET = '0' and c.SEJ_RET = '0' and c.FHO_RET = '0' and c.PMS_RET = '0' and c.DAT_RET = '0' and
c.COH_SEX_RET= '0' and c.COH_NAI_RET = '0' )
and b.eta_num = "330781204"
order by   B.eta_num ,                B.rsa_num
            %if &annee < &annee_fin %then union corr all;
        %end;
        ;
    quit;
%mend pmsi_mco;


proc delete data=orauser.pmsi_mco;run;
%pmsi_mco;


proc delete data=orauser.PMSI_MCO_joined;run;
proc sql;
    create table orauser.PMSI_MCO_joined as
    select 
        a.hospitalisation_id,
		a.ownership,
        a.ben_nir_psa,
        a.ben_rng_gem,
        a.hospitalisation_start_date,
        a.hospitalisation_end_date,
        b.care_site_id,
        a.hospitalisation_source_value,
        a.hospitalisation_type,
		a.admitting_source_value,
		a.main_diagnostic,
		a.other_diagnostic
    from orauser.pmsi_mco a
    left join orauser.care_site b
        on a.eta_num_geo = b.care_site_registration_number
       and a.hospitalisation_start_date >= b.validity_start_date
       and a.hospitalisation_end_date   <= b.validity_end_date
    ;
quit;




%macro pmsi_ssr;

proc sql;
    create table orauser.PMSI_SSR as
    %do annee = &annee_debut %to &annee_fin;

        select
            cats(B.eta_num, B.rha_num)       as hospitalisation_id,
            B.eta_num_geo                    as eta_num_geo,
            case
                when E.sta_eta = "DGF" then 1
                when E.sta_eta = "OQN" then 0
                else .
            end                               as public_ownership,
            C.nir_ano_17                     as ben_nir_psa,
            C.exe_soi_dtd                    as hospitalisation_start_date,
            C.exe_soi_dtf                    as hospitalisation_end_date,
            "SSR"                            as hospitalisation_source_value,
            S.act_typ                        as hospitalisation_type,
            S.ent_mod                        as admitting_source_value,
            B.mor_prp                        as main_diagnostic,
            B.etl_aff                        as other_diagnostic

        from oravue.T_SSR&annee.B as B

        /* On ne garde que le premier RHS par (eta_num, rha_num) */
        inner join (
            select eta_num, rha_num, min(rhs_num) as rhs_num
            from oravue.T_SSR&annee.B
            group by eta_num, rha_num
        ) as R
            on B.eta_num = R.eta_num
           and B.rha_num = R.rha_num
           and B.rhs_num = R.rhs_num

        left join oravue.T_SSR&annee.C as C
            on B.eta_num = C.eta_num
           and B.rha_num = C.rha_num

        left join oravue.T_SSR&annee.S as S
            on B.eta_num = S.eta_num
           and B.rha_num = S.rha_num

        left join oravue.T_SSR&annee.E as E
            on B.eta_num = E.eta_num

        where B.grg_gme not like '90%'
          and B.typ_gen_rha in ('0','4')
          and substr(B.moi_ann,5,2) = "&annee"
          and B.eta_num = "750712184"

        %if &annee < &annee_fin %then union corr all;

    %end;
    ;
quit;

%mend pmsi_ssr;

proc delete data=orauser.PMSI_SSR;run;
%pmsi_ssr;

proc delete data=orauser.PMSI_ssr_joined;run;
proc sql;
    create table orauser.PMSI_ssr_joined as
    select 
        a.hospitalisation_id,
		a.ownership,
        a.ben_nir_psa,
        a.hospitalisation_start_date,
        a.hospitalisation_end_date,
        b.care_site_id,
        a.hospitalisation_source_value,
        a.hospitalisation_type,
		a.admitting_source_value,
		a.main_diagnostic,
		a.other_diagnostic
    from orauser.pmsi_ssr a
    left join orauser.care_site b
        on a.eta_num_geo = b.care_site_registration_number
       and a.hospitalisation_start_date >= b.validity_start_date
       and a.hospitalisation_end_date   <= b.validity_end_date
    ;
quit;


proc delete data=orauser.PMSI_HAD;run;
%macro pmsi_had;

proc sql; 
    %connectora;

    create table orauser.PMSI_HAD as
    %do annee = &annee_debut %to &annee_fin;

        select distinct
            cats(B.eta_num_epmsi, B.rhad_num) as hospitalisation_id,
            B.eta_num_geo                     as eta_num_geo,
            case
                when E.sta_eta = "DGF" then 1
                when E.sta_eta = "OQN" then 0
                else .
            end                               as public_ownership,
            C.nir_ano_17                      as ben_nir_psa,
            coalesce(C.rng_nai,'1')           as ben_rng_gem,
            C.exe_soi_dtd                     as hospitalisation_start_date,
            C.exe_soi_dtf                     as hospitalisation_end_date,

            "HAD"                             as hospitalisation_source_value,
            B.pec_pal                         as hospitalisation_type,
            S.ent_mod                         as admitting_source_value,
            B.dgn_pal                         as main_diagnostic,
            dmpp.other_diagnostic             as other_diagnostic

        /* ===================== */
        /*   TABLE B : 1er SEQ   */
        /* ===================== */
        from oravue.T_HAD&annee.B as B
        inner join (
            select
                eta_num_epmsi,
                rhad_num,
                min(seq_num) as seq_num
            from oravue.T_HAD&annee.B
            group by eta_num_epmsi, rhad_num
        ) as F
            on B.eta_num_epmsi = F.eta_num_epmsi
           and B.rhad_num       = F.rhad_num
           and B.seq_num        = F.seq_num

        join oravue.T_HAD&annee.C as C
          on B.eta_num_epmsi = C.eta_num_epmsi
         and B.rhad_num       = C.rhad_num

        join oravue.T_HAD&annee.S as S
          on B.eta_num_epmsi = S.eta_num_epmsi
         and B.rhad_num       = S.rhad_num

        join oravue.T_HAD&annee.E as E
          on B.eta_num_epmsi = E.eta_num


        /* ===================== */
        /*   DMPP : 1er diag     */
        /*   pour le 1er SEQ     */
        /* ===================== */
        left join (
            select * from connection to oracle (
                select
                    eta_num_epmsi,
                    rhad_num,
                    seq_num,
                    min(dgn_ass_mpp) as other_diagnostic
                from T_HAD&annee.DMPP
                group by eta_num_epmsi, rhad_num, seq_num
            )
        ) as dmpp
          on B.eta_num_epmsi = dmpp.eta_num_epmsi
         and B.rhad_num       = dmpp.rhad_num
         and B.seq_num        = dmpp.seq_num


        join oravue.T_HAD&annee.GRP as grp
          on B.eta_num_epmsi = grp.eta_num_epmsi
         and B.rhad_num       = grp.rhad_num
         and B.seq_num        = grp.seq_num

        where grp.ght_num <> '99'
          and C.nir_ano_17 = "BA8hrAkKbKhVvp_Yy"

        %if &annee < &annee_fin %then union corr all;

    %end;
    ;
quit;

%mend pmsi_had;
%pmsi_had;



proc delete data=orauser.PMSI_had_joined;run;
proc sql;
    create table orauser.PMSI_had_joined as
    select 
        a.hospitalisation_id,
		a.ownership,
        a.ben_nir_psa,
        a.hospitalisation_start_date,
        a.hospitalisation_end_date,
        b.care_site_id,
        a.hospitalisation_source_value,
        a.hospitalisation_type,
		a.admitting_source_value,
		a.main_diagnostic,
		a.other_diagnostic
    from orauser.pmsi_had a
    left join orauser.care_site b
        on a.eta_num_geo = b.care_site_registration_number
       and a.hospitalisation_start_date >= b.validity_start_date
       and a.hospitalisation_end_date   <= b.validity_end_date
    ;
quit;

%macro pmsi_rip;

proc sql;
    %connectora;

    create table orauser.PMSI_RIP as
    %do annee = &annee_debut %to &annee_fin;

        select
            cats(R.eta_num_epmsi, R.rip_num) as hospitalisation_id,
            R.eta_num_two                   as eta_num_geo,
            case
                when E.sta_eta = "DGF" then 1
                when E.sta_eta = "OQN" then 0
                else .
            end                               as public_ownership,
            C.nir_ano_17                    as ben_nir_psa,
            C.exe_soi_dtd                   as hospitalisation_start_date,
            C.exe_soi_dtf                   as hospitalisation_end_date,

            "PSY"                           as hospitalisation_source_value,
            R.for_act                       as hospitalisation_type,
            S.ent_mod                       as admitting_source_value,

            R.dgn_pal                       as main_diagnostic,
            rsad.other_diagnostic           as other_diagnostic

        /* ========================= */
        /*   RSA : 1ère SÉQUENCE     */
        /* ========================= */
        from oravue.T_RIP&annee.RSA as R
        inner join (
            select
                eta_num_epmsi,
                rip_num,
                min(seq_seq_num) as seq_seq_num
            from oravue.T_RIP&annee.RSA
            group by eta_num_epmsi, rip_num
        ) as F
            on R.eta_num_epmsi = F.eta_num_epmsi
           and R.rip_num       = F.rip_num
           and R.seq_seq_num   = F.seq_seq_num

        left join oravue.T_RIP&annee.C as C
               on R.eta_num_epmsi = C.eta_num_epmsi
              and R.rip_num       = C.rip_num

        left join oravue.T_RIP&annee.S as S
               on R.eta_num_epmsi = S.eta_num_epmsi
              and R.rip_num       = S.rip_num

        left join oravue.T_RIP&annee.E as E
               on R.eta_num_epmsi = E.eta_num


        /* ================================= */
        /*   RSAD : 1er diagnostic associé   */
        /*   pour la 1ère séquence           */
        /* ================================= */
        left join (
            select * from connection to oracle (
                select
                    eta_num_epmsi,
                    rip_num,
                    seq_seq_num,
                    min(ass_dgn) as other_diagnostic
                from T_RIP&annee.RSAD
                group by eta_num_epmsi, rip_num, seq_seq_num
            )
        ) as rsad
          on R.eta_num_epmsi = rsad.eta_num_epmsi
         and R.rip_num       = rsad.rip_num
         and R.seq_seq_num   = rsad.seq_seq_num


        where C.nir_ano_17 = "BcCr4pwgSUgpUm76W"

        %if &annee < &annee_fin %then union corr all;

    %end;
    ;
quit;

%mend pmsi_rip;

proc delete data=orauser.PMSI_RIP;run;
%pmsi_rip;


proc delete data=orauser.pmsi_rip_joined;run;
proc sql;
    create table orauser.pmsi_rip_joined as
    select 
        a.hospitalisation_id,
		a.ownership,
        a.ben_nir_psa,
        a.hospitalisation_start_date,
        a.hospitalisation_end_date,
        b.care_site_id,
        a.hospitalisation_source_value,
        a.hospitalisation_type,
		a.admitting_source_value,
		a.main_diagnostic,
		a.other_diagnostic
    from orauser.pmsi_rip a
    left join orauser.care_site b
        on a.eta_num_geo = b.care_site_registration_number
       and a.hospitalisation_start_date >= b.validity_start_date
       and a.hospitalisation_end_date   <= b.validity_end_date
    ;
quit;