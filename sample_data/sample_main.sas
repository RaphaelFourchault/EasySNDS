/* Options pour vérifier la syntaxe sans exécuter le code */

/*options syntaxcheck obs=0 ;*/

/* === Déclaration des paramètres du code === */

/* Variables globales */

    
/* Bornes temporelles de l'échantillon - à modifier selon les besoins */
%let DEBUT = 20180101; /*Date de D�but de Soins sous la forme AAAAMMJJ, conserver le nom de la variable **/
%let FIN = 20201231; /*Date de Fin de Soins sous la forme AAAAMMJJ, conserver le nom de la variable. **/

%let taille_echantillon = 50; /* Taille de l'échantillon - à modifier selon les besoins */ 

/* Paramètres pour la macro magic_loop - NE PAS MODIFIER */ 
%LET BORNE = 1; /* 1 : Oui 0 : Non.  Indique si on a une Date de fin soins en param�tre de la requete. Si 0 La date de fin de soins sera celle du derni�r  mois dispo**/
%LET NBFLUX = 0; /* Indique le Nombre de mois de Flux prix en compte apr�s Date de Fin de Soins  Modification du Param�tre non n�c�ssaire si si BORNE=0 **/

/* Bibliothèque de destination */
%let chemin_sample = %sysget(HOME)/sasdata/sasdata1/sample;
LIBNAME sample "&chemin_sample";

/* === Import des macros utiles === */

    /* Macros pour le DCIR */ 

%include "%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/ext_dcir/ext_referentiel_ben.sas";  /* référentiels */
%include "%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/ext_dcir/ext_er_prs_f.sas"; /* table des prestations */
%include "%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/ext_dcir/ext_dcir_affine.sas"; /* tables affinées */ 

    /* Macros pour le PMSI */ 

%include "%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/ext_pmsi/ext_tables_C_CSTC.sas";  /* tables de chaînage */ 
%include "%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/ext_pmsi/ext_tables_PMSI.sas";  /* tables détaillées PMSI */
 
/* === Import des fichiers externes === */ 

    /* Clés de jointure des tables de chaînage PMSI */ 

proc import 
    datafile="%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/ext_pmsi/tables_c_cstc.txt"
    out=work.variables_patient_tables
    dbms=dlm
    replace;
    delimiter=',';
    guessingrows=max; /* Parcourt tout le fichier pour déduire les longueurs des variables */
    getnames=yes;
run;

    /* Correspondance table de chaînage - table détaillée pour le PMSI */ 

proc import 
    datafile="%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/ext_pmsi/tables_with_join_keys.txt" 
    out=work.variables
    dbms=dlm
    replace;
    delimiter=','; 
    guessingrows=max; /* Parcourt tout le fichier pour déduire les longueurs des variables */
    getnames=yes; /* Indique que la première ligne contient les noms des colonnes */
run;

/* === Réalisation de l'échantillonage du SNDS === */ 

    /* Tirage au sort de n ben_nir_psa */

/* Ce code permet de créer un échantillon à partir d'une base de N ben_nir_psa tirés au hasard */
/* On récupère ensuite la liste des BEN_IDT_ANO associés à ces ben_nir_psa */
/* Enfin, on récupère la liste complète des ben_nir_psa associés aux ben_idt_ano */ 


/* 1. Récupération de N ben_nir_psa et ben_idt_ano */ 

PROC SURVEYSELECT DATA=ORAVUE.IR_BEN_R() 
	OUT=WORK.SampleIR_BEN_RN
	METHOD=SRS
	N=&taille_echantillon;
	ID BEN_IDT_ANO BEN_IDT_TOP BEN_NIR_PSA BEN_NIR_ANO BEN_RNG_GEM;
RUN;

QUIT;


/* 2. Copie dans ORAUSER */ 
data orauser.IR_BEN_RN;
	set work.SampleIR_BEN_RN;
run;

/* 3. Récupération de tous les ben_nir_psa associés */ 

proc sql;
	%connectora;
	CREATE TABLE ORAUSER.IR_BEN_R_ECH AS 
	SELECT * from connection to Oracle (
	   	SELECT DISTINCT  
	        ir.ben_nir_psa,
			ir.ben_rng_gem
	    FROM 
			IR_BEN_RN ir_ech 
			JOIN IR_BEN_R ir USING(ben_idt_ano)
	);
	disconnect from oracle ; 
	QUIT;

/* 4. Sauvegarde de la table dans sasdata1 */ 

DATA sample.IR_BEN_R_ECH;
	set ORAUSER.IR_BEN_R_ECH;
RUN; 

/* 5.Suppression des tables */ 

proc sql;
    %connectora
    execute (
        DROP TABLE IR_BEN_RN 
    ) by oracle;
    disconnect from oracle;
quit;

    /* Extraction DCIR */

        /* Référentiels */ 

%ext_referentiels(table=ir_ben_r, produit=oravue);
%ext_referentiels(table=ir_imb_r, produit=oravue);
%ext_referentiels(table=ir_orc_r, produit=oravue);
%ext_referentiels(table=ir_vac_f, produit=consopat);

        /* Table des prestations */ 

%ext_join_keys_dcir();  /* Extraction des clés de jointure */
%ext_er_prs_f ();       /* Extraction des données de la table des prestations ER_PRS_F */ 

        /* Tables affinées */

/* Extraction pour les tables avec 9 clés de jointure */ 
 
%ext_dcir(table=tip);
%ext_dcir(table=aro);
%ext_dcir(table=cam);
%ext_dcir(table=bio);
%ext_dcir(table=pha);
%ext_dcir(table=ucd);
%ext_dcir(table=dtr);
%ext_dcir(table=trs);
%ext_dcir(table=ete);
%ext_dcir(table=inv);
%ext_dcir(table=rat);

/* Extraction pour les tables avec 7 clés de jointure */

%ext_dcir(table=dct, nb_cles=7);

    /* Extraction PMSI */
/* Années de début et de fin */

%let annee_debut = %substr(&DEBUT, 3, 2);
%let annee_fin = %substr(&FIN, 3, 2);


        /* Tables de chaînage */
/* On boucle sur les lignes du fichier contenant les clés de jointure, et sur l'année */
/* à encapsuler dans une macro */ 
%macro c_cstc_tables();
    %do annee = &annee_debut %to &annee_fin;
        data _null_;
            set work.variables_patient_tables;
            call execute(cats('%nrstr(%extract_pmsi_c_cstc_join_keys)(', 
                              "&annee", 
                              ',', produit, 
                              ',', table, 
                              ',', sej_num, 
                              ',', etab_num, 
                              ');'));
        run;
    %end;
%mend c_cstc_tables;

        /* Tables détaillées */ 

        /*idem */ 
%macro all_tables();
    %do annee = &annee_debut %to &annee_fin;
        data _null_;
            set work.variables;
            call execute(cats('%nrstr(%extract_pmsi_all)(', 
                              "&annee", 
                              ',', produit, 
                              ',', table, 
                              ',', table_c,
                              ',', sej_num, 
                              ',', etab_num, 
                              ');'));
        run;
        /* Suppression des tables contenant les clés de jointure pour l'année*/ 
            /* MCO c */
        proc sql;
            %connectora
            execute (
                DROP TABLE MCO_&annee.C_join_keys
            ) by oracle;
            disconnect from oracle;
        quit;
            /* MCO CSTC */
        proc sql;
            %connectora
            execute (
                DROP TABLE MCO_&annee.CSTC_join_keys
            ) by oracle;
            disconnect from oracle;
        quit;
            /* SSR C */
        proc sql;
            %connectora
            execute (
                DROP TABLE SSR_&annee.C_join_keys
            ) by oracle;
            disconnect from oracle;
        quit;
            /* SSR CSTC */
        proc sql;
            %connectora
            execute (
                DROP TABLE SSR_&annee.CSTC_join_keys
            ) by oracle;
            disconnect from oracle;
        quit;
            /* HAD C */
        proc sql;
            %connectora
            execute (
                DROP TABLE HAD_&annee.C_join_keys
            ) by oracle;
            disconnect from oracle;
        quit;
            /* RIP C */ 
        proc sql;
            %connectora
            execute (
                DROP TABLE RIP_&annee.C_join_keys
            ) by oracle;
            disconnect from oracle;
        quit;
    %end;

%mend all_tables;

%c_cstc_tables();
%all_tables();

/* Suppression de la table IR_BEN_R_ECH */ 

proc sql;
    %connectora
    execute (
        DROP TABLE IR_BEN_R_ECH 
    ) by oracle;
    disconnect from oracle;
quit;

/* Désactivation des options de vérification de la syntaxe */

options nosyntaxcheck obs=max;