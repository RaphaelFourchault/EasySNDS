/* Options pour vérifier la syntaxe sans exécuter le code */

/*options syntaxcheck obs=0 ;*/

/* Ce programme extrait les tables affinées du DCIR, grâce aux clés de jointures de ER_PRS_F */ 

/* 1. Paramètres pour la magic loop */ 
LIBNAME sample "%sysget(HOME)/sasdata/sasdata1/sample";

%include "%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/variables_for_magic_loop.sas";

/* 2. Macro requête pour la magic loop */

%macro ext_referentiels(table, produit);
/* Extraction des données pour la table ER_table_F */

    PROC SQL;
        CREATE TABLE WORK.&table._temp AS 
        SELECT 
            &table..*
        FROM &produit..&table t1 /* Sélection des ligne de la table ER_&table._F correspondant aux clés de jointure de ER_PRS_F sélectionnées */ 
        JOIN orauser.ir_ben_r_ech ir
        ON t1.ben_nir_psa = ir.ben_nir_psa 
        ;
    QUIT;

    data sample.&table;
        set work.&table._temp;
    run; 

%mend ext_referentiels;

/* Extraction pour les tables avec 9 clés de jointure */ 

%ext_referentiels(table=ir_imb_r, produit=oravue);
%ext_referentiels(table=ir_orc_r, produit=oravue);
%ext_referentiels(table=ir_vac_f, produit=consopat);


/* Désactivation des options de vérification de la syntaxe */

options nosyntaxcheck obs=max;
