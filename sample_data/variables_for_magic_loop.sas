LIBNAME sample "%sysget(HOME)/sasdata/sasdata1/sample";

/* Variables pour la macro magic_loop */ 

%LET BORNE = 1; /* 1 : Oui 0 : Non.  Indique si on a une Date de fin soins en param�tre de la requete. Si 0 La date de fin de soins sera celle du derni�r  mois dispo**/

%LET DEBUT = 20180101; /*Date de D�but de Soins sous la forme AAAAMMJJ **/

%LET FIN = 20181231; /*Date de Fin de Soins sous la forme AAAAMMJJ. Modification du Param�tre non n�c�ssaire si BORNE=0 **/

%LET NBFLUX = 0; /* Indique le Nombre de mois de Flux prix en compte apr�s Date de Fin de Soins  Modification du Param�tre non n�c�ssaire si si BORNE=0 **/
