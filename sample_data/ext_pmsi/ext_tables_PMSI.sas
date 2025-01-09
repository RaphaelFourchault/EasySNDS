/* Options pour v�rifier la syntaxe sans ex�cuter le code */

/*options syntaxcheck obs=0 ;*/

/* Ce programme extrait les tables affin�es du DCIR, gr�ce aux cl�s de jointures de ER_PRS_F */ 

/* 1. Param�tres g�n�riques */



/* A. R�cup�ration des cl�s de jointure dans la table &table. du &produit. 20&annee.
On r�cup�re &etab_num, rsa_num */ 


/* B. Extraction des donn�es de la table &table. */

%macro extract_pmsi_all(annee, produit, table, table_chainage, sej_num, etab_num);
    proc sql; 
        %connectora;
        CREATE TABLE sample.T_&produit.&annee.&table AS
            SELECT * FROM connection to Oracle (
            SELECT 
                &table..*
            FROM T_&produit.&annee.&table &table 
            JOIN &produit._&annee.&table_chainage._join_keys jk 
            ON &table..&etab_num = jk.&etab_num
                AND &table..&sej_num = jk.&sej_num
            );
        disconnect from oracle ; 
    quit;
%mend extract_pmsi_all;



/* Lancement des macros */ 

/* On boucle sur les lignes du fichier en entr�e */


%let annee=&annee.;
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
