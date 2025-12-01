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

proc sql;
    create table provider as
    select *,
           put(input(specialty, 8.), specialty_fmt.) as specialty_label
    from orauser.provider;
quit;