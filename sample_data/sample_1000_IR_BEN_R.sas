/* Ce code permet de créer un échantillon à partir d'une base de 1000 ben_nir_psa tirés au hasard */
/* On récupère ensuite la liste des BEN_IDT_ANO associés à ces ben_nir_psa */
/* Enfin, on récupère la liste complète des ben_nir_psa associés aux ben_idt_ano */ 

%include "%sysget(HOME)/sasdata/sasdata1/prg/echantillonage/variables_for_magic_loop.sas";

/* 1. Récupération de 1000 ben_nir_psa et ben_idt_ano */ 

PROC SURVEYSELECT DATA=ORAVUE.IR_BEN_R() 
	OUT=WORK.SampleIR_BEN_R1000
	METHOD=SRS
	N=1000;
	ID BEN_IDT_ANO BEN_IDT_TOP BEN_NIR_PSA BEN_NIR_ANO BEN_RNG_GEM;
RUN;

QUIT;


/* 2. Copie dans ORAUSER */ 
data orauser.IR_BEN_R1000;
	set work.SampleIR_BEN_R1000;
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
			IR_BEN_R1000 ir_ech 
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
        DROP TABLE IR_BEN_R1000 
    ) by oracle;
    disconnect from oracle;
quit;