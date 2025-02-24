/* Si on fonctionne à partir d'un échantillon, on doit s'assurer que la bibliothèque sample est bien déclarée */

%let chemin_sample = %sysget(HOME)/sasdata/sasdata1/sample;
LIBNAME sample "&chemin_sample";

/* Les échantillons sont stockés dans des tables SAS */
/* La généralisation en vue impose de stocker dans ORAUSER le temps de la création pour la réplicabilité */ 

/* Ici, on a besoin de la table IR_BEN_R */ 
data orauser.sampIR_BEN_R;
    set sample.IR_BEN_R;
run;

data orauser.sampIR_BEN_R;
    set sample.IR_BEN_R;
run;


proc sql; 
    %connectora;
	CREATE TABLE ORAUSER.PERSON_IDENTIFIERS AS 
	SELECT * from connection to Oracle (
	   	SELECT   
			DISTINCT
	        ir.ben_idt_ano AS ben_idt_ano,
			ir.ben_nir_psa AS ben_nir_psa,
            ir.ben_rng_gem AS ben_rng_gem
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
