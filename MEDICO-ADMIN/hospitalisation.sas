%let DEBUT = 20200101; /*Date de Debut de Soins sous la forme AAAAMMJJ, conserver le nom de la variable */
%let FIN = 20231231; /*Date de Fin de Soins sous la forme AAAAMMJJ, conserver le nom de la variable. */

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


%macro pmsi_mco;
    proc sql;
        create table orauser.PMSI_MCO as
        %do annee = &annee_debut %to &annee_fin;

            select
                B.eta_num                        as eta_num,
                B.rsa_num                        as rsa_num,
                U.eta_num_geo                    as eta_num_geo,
				E.sta_eta						 as sta_eta,
				E.soc_rai						 as soc_rai,
                &annee                           as annee,
                C.nir_ano_17                     as ben_nir_psa,
                coalesce(C.rng_nai,'1')          as ben_rng_gem,
                C.exe_soi_dtd                    as hospitalisation_start_date,
                C.exe_soi_dtf                    as hospitalisation_end_date,
                %if &annee < 2016 %then %do;
                    B.eta_num                    as care_site_source_value,
                %end;
                %else %do;
                    B.eta_num_geo                as care_site_source_value,
                %end;
                "MCO"                            as hospitalisation_source_value,
                B.sej_typ                        as hospitalisation_type,
                B.ent_mod                        as admitting_source_value,
                B.dgn_pal                        as main_diagnostic

            from orauser.sampT_MCO&annee.B as B
            left join orauser.sampT_MCO&annee.C as C
                   on B.eta_num = C.eta_num
                  and B.rsa_num = C.rsa_num
            left join (
                select eta_num, rsa_num, eta_num_geo
                from orauser.sampT_MCO&annee.UM
                where rum_ord_num = 1
            ) as U
                   on B.eta_num = U.eta_num
                  and B.rsa_num = U.rsa_num
			left join orauser.sampT_MCO&annee.E as E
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


            %if &annee < &annee_fin %then union corr all;
        %end;
        ;
    quit;
%mend pmsi_mco;



proc sql;
    create table orauser.PMSI_MCO_joined as
    select 
        a.*,
        b.care_site_registration_number,
        b.validity_start_date,
        b.validity_end_date,
        b.care_site_name, 
        b.care_site_id
    from orauser.pmsi_mco a
    left join orauser.care_site b
        on coalesce(a.eta_num_geo, a.eta_num) = b.care_site_registration_number
       and a.hospitalisation_start_date >= b.validity_start_date
       and a.hospitalisation_end_date   <= b.validity_end_date
    ;
quit;



data pmsi_mco_joined;
    set orauser.pmsi_mco_joined;
    
    /* Conversion des dates SAS (format num 8 datetime20) vers le format YYYY-MM-DD */
    /* Les dates SAS datetime20 sont stockées comme nombre de secondes depuis 1960-01-01 */
    /* On les convertit d'abord en dates puis au format ISO */
    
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
    care_site_id_string = strip(care_site_registration_number) || 
                         strip(validity_start_date_formatted) || 
                         strip(validity_end_date_formatted);
    
    /* Calcul du hachage SHA-256 */
    care_site_id2 = lowcase(put(sha256(care_site_id_string), $hex64.));
    
    /* Optionnel : affichage pour vérification */
    put "Original string: " care_site_id_string;
    put "SHA-256 hash: " care_site_id2;
run;

proc sql;
    create table PMSI_MCO_joined_test as
    select 
        a.* ,
        b.care_site_registration_number,
        b.validity_start_date,
        b.validity_end_date,
        b.care_site_name, 
		b.care_site_id, 
		a.care_site_id2,
		b.location_id
    from pmsi_mco_joined a
    left join orauser.care_site b
        on a.care_site_id2 = b.care_site_id
    ;
quit;



%load_PMSI_data(SSR, B);
%load_PMSI_data(SSR, C);
%load_PMSI_data(SSR, S);

%macro pmsi_ssr;

    proc sql;
        create table orauser.PMSI_SSR as
        %do annee = &annee_debut %to &annee_fin;

            select
                B.eta_num                        as eta_num,
                B.rha_num                        as rha_num,
				B.rhs_num                        as rhs_num,
                &annee                           as annee,
                C.nir_ano_17                     as ben_nir_psa,
                C.exe_soi_dtd                    as hospitalisation_start_date,
                C.exe_soi_dtf                    as hospitalisation_end_date,
                %if &annee < 2016 %then %do;
                    B.eta_num                    as care_site_source_value,
                %end;
                %else %do;
                    B.eta_num_geo                as care_site_source_value,
                %end;
                "SSR"                            as hospitalisation_source_value,
                S.act_typ                        as hospitalisation_type,
                S.ent_mod                        as admitting_source_value,
                B.mor_prp                        as main_diagnostic

            from orauser.sampT_SSR&annee.B as B
            join orauser.sampT_SSR&annee.C as C
            on B.eta_num = C.eta_num
               and B.rha_num = C.rha_num
			join orauser.sampT_SSR&annee.S as S
			on B.eta_num = S.eta_num
               and B.rha_num = S.rha_num 

            %if &annee < &annee_fin %then union corr all
        %end;
        ;
    quit;

%mend pmsi_ssr;

%pmsi_ssr;



%load_PMSI_data(HAD, B);
%load_PMSI_data(HAD, C);
%load_PMSI_data(HAD, S);

%macro pmsi_had;

    proc sql;
        create table orauser.PMSI_HAD as
        %do annee = &annee_debut %to &annee_fin;

            select
                B.eta_num_epmsi                  as eta_num,
                B.rhad_num                       as rhad_num,
				B.seq_num                        as seq_num,
				B.sseq_num                       as sseq_num,
                &annee                           as annee,
                C.nir_ano_17                     as ben_nir_psa,
				coalesce(C.rng_nai,'1')          as ben_rng_gem,
                C.exe_soi_dtd                    as hospitalisation_start_date,
                C.exe_soi_dtf                    as hospitalisation_end_date,
                %if &annee < 2016 %then %do;
                    B.eta_num_epmsi                    as care_site_source_value,
                %end;
                %else %do;
                    B.eta_num_geo                as care_site_source_value,
                %end;
                "HAD"                            as hospitalisation_source_value,
                B.pec_pal                        as hospitalisation_type,
                S.ent_mod                        as admitting_source_value,
                B.dgn_pal                        as main_diagnostic

            from orauser.sampT_HAD&annee.B as B
            join orauser.sampT_HAD&annee.C as C
            on B.eta_num_epmsi = C.eta_num_epmsi
               and B.rhad_num = C.rhad_num
			join orauser.sampT_HAD&annee.S as S
			on B.eta_num_epmsi = S.eta_num_epmsi
               and B.rhad_num = S.rhad_num 

            %if &annee < &annee_fin %then union corr all
        %end;
        ;
    quit;

%mend pmsi_had;

proc sql;
   drop table orauser.PMSI_HAD;
quit;

%pmsi_had;




%load_PMSI_data(RIP, RSA);
%load_PMSI_data(RIP, C);
%load_PMSI_data(RIP, S);

%macro pmsi_rip;

    proc sql;
        create table orauser.PMSI_RIP as
        %do annee = &annee_debut %to &annee_fin;

            select
                R.eta_num_epmsi                  as eta_num,
                R.rip_num                        as rip_num,
                &annee                           as annee,
                C.nir_ano_17                     as ben_nir_psa,
                C.exe_soi_dtd                    as hospitalisation_start_date,
                C.exe_soi_dtf                    as hospitalisation_end_date,
                %if &annee < 2016 %then %do;
                    R.eta_num_epmsi                    as care_site_source_value,
                %end;
                %else %do;
                    R.eta_num_epmsi                as care_site_source_value,
                %end;
                "PSY"                            as hospitalisation_source_value,
                R.for_act                        as hospitalisation_type,
                S.ent_mod                        as admitting_source_value,
                R.dgn_pal                        as main_diagnostic

            from orauser.sampT_RIP&annee.RSA as R
            join orauser.sampT_RIP&annee.C as C
            on R.eta_num_epmsi = C.eta_num_epmsi
               and R.rip_num = C.rip_num
			join orauser.sampT_RIP&annee.S as S
			on R.eta_num_epmsi = R.eta_num_epmsi
               and R.rip_num = S.rip_num 

            %if &annee < &annee_fin %then union corr all
        %end;
        ;
    quit;

%mend pmsi_rip;

%pmsi_rip;

