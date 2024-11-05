%macro xTract_0(Datext=, tab_c=COHORTE, ext_t=201201);
		
		%let EXT_SOR = test.&tab_a._&ext_t.;
		proc sql ;
			%connectora ;
		 	CREATE TABLE LIB_EXT._PRS AS 
		  	SELECT * from connection to Oracle (
			SELECT
				c.ben_nir_psa 
			FROM &tab_c. c  
		    );
		        disconnect from oracle ; 
		quit ;
	
		
%mend xTract_0;