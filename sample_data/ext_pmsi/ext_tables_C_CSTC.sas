/* Options pour vérifier la syntaxe sans exécuter le code */

/*options syntaxcheck obs=0 ;*/

/* Ce programme extrait les tables affinées du DCIR, grâce aux clés de jointures de ER_PRS_F */ 

/* 1. Paramètres génériques */
LIBNAME sample "%sysget(HOME)/sasdata/sasdata1/sample";

%include "%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/variables_for_magic_loop.sas";

/* Importer du fichier contenant les informations sur les tables */
proc import datafile="%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/ext_pmsi/tables_c_cstc.txt"
    out=work.variables
    dbms=dlm
    replace;
    delimiter=',';
    getnames=yes;
run;

%macro extract_pmsi_c_cstc_join_keys(annee, produit, table, sej_num, etab_num);
    /* A. Récupération des clés de jointure dans la table &table. du &produit. 20&annee.
On récupère eta_num, rsa_num */ 

    proc sql;
        %connectora;
        CREATE TABLE orauser.&produit._&annee.&table._join_keys AS
            SELECT * FROM connection to Oracle (
            SELECT 
                &sej_num,
                &etab_num 
            FROM T_&produit.&annee.&table &table 
            JOIN ir_ben_r_ech ir 
            ON ir.ben_nir_psa = &table..nir_ano_17 
            );
        disconnect from oracle;
    quit;


    /* B. Extraction des données de la table &table. */

    proc sql; 
        %connectora;
        CREATE TABLE sample.T_&produit.&annee.&table. AS
            SELECT * FROM connection to Oracle (
            SELECT 
                &table..*
            FROM T_&produit.&annee.&table. &table.
            JOIN &produit._&annee.&table._join_keys jk 
            ON &table..&etab_num = jk.&etab_num
                AND &table..&sej_num = jk.&sej_num
            );
        disconnect from oracle ; 
    quit;

%mend extract_pmsi_c_cstc_join_keys;


/* Lancement des macros */ 

/* On boucle sur les lignes du fichier en entrée */

%let annee=18;
data _null_;
    set work.variables;
    call execute(cats('%nrstr(%extract_pmsi_c_cstc_join_keys)(', 
                      "&annee", 
                      ',', produit, 
                      ',', table, 
                      ',', sej_num, 
                      ',', etab_num, 
                      ');'));
run;