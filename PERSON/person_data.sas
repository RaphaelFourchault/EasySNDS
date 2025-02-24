/* Si on fonctionne à partir d'un échantillon, on doit s'assurer que la bibliothèque sample est bien déclarée */

%let chemin_sample = %sysget(HOME)/sasdata/sasdata1/sample;
LIBNAME sample "&chemin_sample";

/* Les échantillons sont stockés dans des tables SAS */
/* La généralisation en vue impose de stocker dans ORAUSER le temps de la création pour la réplicabilité */ 

/* Ici, on a besoin de la table IR_BEN_R, on la copie donc dans ORAUSER */ 

data orauser.sampIR_BEN_R;
    set sample.IR_BEN_R;
run;

proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.PERSON_DATA AS 
	SELECT * from connection to Oracle (
	   	SELECT   
	        ir.ben_idt_ano AS ben_idt_ano,
			ir.ben_idt_top AS ben_idt_top,
            ir.ben_nai_moi AS month_of_birth,
            ir.ben_nai_ann AS year_of_birth,
            ir.ben_sex_cod AS gender

	    FROM 
			sampIR_BEN_R ir
	);
	disconnect from oracle ; 
	QUIT;

/* On supprime la table intermédiaire */ 

proc sql;
    %connectora
    execute (
        DROP TABLE sampIR_BEN_R
    ) by oracle;
    disconnect from oracle;
quit;