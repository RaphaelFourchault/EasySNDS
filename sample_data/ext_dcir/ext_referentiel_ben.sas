/* Cette macro extrait les tables affinées du DCIR, grâce aux clés de jointures de ER_PRS_F */ 

%macro ext_referentiels(table, produit);
    PROC SQL;
        CREATE TABLE sample.&table._temp AS 
        SELECT 
            &table..*
        FROM &produit..&table t1 /* Sélection des ligne de la table ER_&table._F correspondant aux clés de jointure de ER_PRS_F sélectionnées */ 
        JOIN orauser.ir_ben_r_ech ir
        ON t1.ben_nir_psa = ir.ben_nir_psa 
        ;
    QUIT;

%mend ext_referentiels;