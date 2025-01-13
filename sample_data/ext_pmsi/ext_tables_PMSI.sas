/* Cette macro sert à extraire toutes les tables hospitalières, à partir des tables de chaînage extraites */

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



