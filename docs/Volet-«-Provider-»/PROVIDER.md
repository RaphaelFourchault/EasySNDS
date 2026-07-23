# Description de la table

Table PROVIDER des professionnels de santé (PS). Sont considérés comme PS tous les professionnels de santé de la nomenclature IR_CAT_V, dont les spécialités sont renseignées dans IR_SPE_V pour les médecins et IR_ACT_V pour tous les autres professionnels de santé. 

Un PS peut disposer de plusieurs lieux où il exerce son activité. Chaque ligne dans PROVIDER correspond à un 'provider_practice_location_id', correspondant à un PS _x_ numéro du cabinet où la prestation est réalisée _x_ existence effective de la commune d'implantation du cabinet. Cet identifiant est créé afin qu'à une ligne de PROVIDER ne corresponde qu'un unique location_id. L'identifiant provider_practice_id correspond à un PS _x_ numéro du cabinet où la prestation est réalisée. Afin de regrouper l’activité d’un PS sous un même numéro, la table dispose également du numéro de cabinet principal (provider_id) du PS. Ce numéro permet de regrouper toute l’activité du professionnel de santé à une date donnée. Il permet également d'historiciser les données de localisation des cabinets pour un même médecin, puisqu'il stable au cours du temps pour une extraction donnée. 

Cette table PROVIDER est issue de la table DA_PRA_R dans le schéma d'origine du SNDS. Elle ne contient qu'une ligne par provider_practice_location_id (contrairement à DA_PRA_R, pour qui une nouvelle ligne pour chaque PFS_PFS_NUM remonte chaque mois), prépare la table aux jointures avec provider_practice_id et location_id, et regroupe les informations essentielles de DA_PRA_R. 


Pour aller plus loin, notamment si l'on veut créer un historique des localisations des cabinets principaux d'un médecin : Fiches thématiques [[1](https://documentation-snds.health-data-hub.fr/snds/fiches/DA_PRA_R.html#liste-des-variables-presentes-en-restitution), [2](https://documentation-snds.health-data-hub.fr/snds/fiches/professionnel_sante.html)] sur le site du HDH. 


<!-- La table contient toutes les caractéristiques des PS : sexe, date de naissance, date de début d'activité en libéral, date de début d'activité dans le cabinet correspondant au PFS_PFS_NUM de la ligne (un PFS_PFS_NUM correspond à un PS intersecté à un cabinet d'exercice du PS), commune de ce cabinet.  
La base contient également des variables sur les motifs de cessation d'activité.
La base est mise à jour chaque mois, créant une nouvelle ligne pour chaque PFS_PFS_NUM en renseignant ses caractéristiques de pratique mises à jour. Les informations de nature d'exercice remontent depuis janvier 2007. 
 -->



| **Nom variable** | **Description** | **Type**       | **Obligatoire** | **Exemple** |
|-------------------|-----------------|----------------|------------------|-------------|
| **provider_practice**   | Identifiant CNAM du cabinet x PS. | VARCHAR(20) | Oui          | A69336725     |
| **main_practice**   | Rang du cabinet | VARCHAR(20) | Oui          | '00'= cabinet principal     |
| **practice_start** | Date d'installation du PS dans le cabinet. | DATE     | Oui          |        20050801     |
| **practice_end** | Date de cessation d'activité du PS dans le cabinet. | DATE     | Oui          |        20250801     |
| **zip_code** | Code commune INSEE | INTEGER     | Oui          |  67224           |
| **location_id** | Identifiant unique de la commune. | VARCHAR(50)     | Oui          |  XXXXXXXXXX           |
| **overbilling**       | Droit à dépassement du PS dans ce cabinet. | VARCHAR(1)     | Oui          |       Y      |
| **activity_type**      | Nature d'activité du PS. | NUMERIC     | Oui          | 01            |
| **provider**   | Identifiant de chaînage du PS. | VARCHAR(20)  | Oui          | A69336719          |
| **SEXE** | Sexe du PS. | VARCHAR(1)        | Oui          |      F       |
| **birth_year**   | Année de naissance du PS. | DATE        | Oui          |  1984           |
| **specialty**      | Spécialité du PS. | NUMERIC     | Oui          | 19; 55        |
| **activity_start**   | Date de début d'activité du PS. | DATE     | Oui          |       2012-07-01      |
| **validity_start_date**   | Date de début d'existence de la commune INSEE| DATE     | Oui          |       1974-01-01      |
| **validity_end_date**   | Date de fin d'existence de la commune INSEE | DATE     | Oui          |       2099-12-31      |
| **provider_practice_id**      | Identifiant unique du cabinet x PS x existence de la commune. | VARCHAR(50)     | Oui          |             |

# Description des transformations à partir du SNDS

 | **Nom variable**   | **Tables sources utilisées** | **Variables utilisées** | **Règles de la transformation** |
|---------------------|------------------------------|--------------------------|----------------------------------|
| **provider_practice**     | DA_PRA_R                     |      PFS_PFS_NUM                    |Correspondance directe            |
| **main_practice**     | DA_PRA_R                     |      ACT_CAB_COD                    |'00'= cabinet principal           |
| **practice_start**     | DA_PRA_R                    |EXC_EFF_DSD              |Correspondance directe|
| **practice_end**     | DA_PRA_R                    |EXC_EFF_DSD              |Correspondance directe OU étude du volume d'activité dans ER_PRS_F|
| **zip_code**     | DA_PRA_R                    |PFS_COD_POS              |Correspondance directe|
| **location_id**   | DA_PRA_R & LOCATION        |PFS_COD_POS et PFS_EXC_COM, validity_start_date, validity_end_date            |2 premiers caractères de PFS_COD_POS concaténés avec    PFS_EXC_COM, dates de validité INSEE de la commune, hash du code commune et des bornes de validité temporelle de la commune       |
| **overbilling**        | DA_PRA_R | PRA_IDP_DDP |Correspondance directe|
| **activity_type**        | DA_PRA_R | EXC_EXC_NAT |Correspondance directe|
| **provider**     | DA_PRA_R                     |        STA_PFS_NUM                  |Correspondance directe            |
| **SEXE** | DA_PRA_R                   |  IPP_SEX_COD            |Correspondance directe|
| **birth_year** | DA_PRA_R                     |    IPP_ANN_NAI          |Correspondance directe|
| **specialty**  | DA_PRA_R                     |PFS_PRA_SPE               |si PFS_CAT_COD= 1 alors specialty = PFS_SPE_COD à valeurs IR_SPE_V sinon specialty = PFS_SPE_COD à valeurs IR_ACT_V, format SAS dans orauser            |
| **activity_start**         | DA_PRA_R                         |    PFS_ACP_DSD                      |Correspondance directe |
| **validity_start_date** | LOCATION                     |    validity_start_date          |jointure sur code commune INSEE et bornes temporelles d'activité du cabinet x existence de la commune|
| **validity_end_date** | LOCATION                     |    validity_end_date          |jointure sur code commune INSEE et bornes temporelles d'activité du cabinet x existence de la commune|
| **provider_practice_id**        |        DA_PRA_R  & LOCATION                    |    PFS_PFS_NUM, PFS_EXC_COM, PFS_COD_POS, validity_start_date, validity_end_date                      |Hachage du PFS_PFS_NUM et des dates encadrant l'existence effective de la commune du cabinet x PS|

# Dictionnaire des codes

| **variable** | **format** |
| --------| -------- |
| specialty | Un format a été créé sous SAS. Il concatène les nomenclatures IR_ACT_V et IR_SPE_V. Dans le SNDS d'origine, la spécialité est donnée par IR_SPE_V pour les praticiens dont PFS_CAT_COD est égal à 1 (médecins) et par IR_ACT_V sinon. L'intersection des codes des spécialités des deux tables étant nulle, elles sont concaténées pour obtenir un format de toutes les spécialités possibles. Le code du format se trouve dans l'onglet PROVIDER sous le nom **format_provider.sas**. Un fichier csv contenant la correspondance entre code spécialité et libellé spécialité s'y trouve sous le nom **format_spe_provider.csv**. |
| activity_type | Se référer au lien suivant du Health Data Hub, table de valeurs "Codes nature d'exercice" : https://documentation-snds.health-data-hub.fr/snds/fiches/da_pra_r.html#liste-des-variables-presentes-en-restitution |


# ⚠️ Avertissement sur la qualité des données

1. Localisation d'un practice_id. Dans la table d'origine DA_PRA_R, il arrive (8% des cas) qu'un PFS_PFS_NUM corresponde à au moins deux communes au cours du temps, sans que cela soit expliqué par des changements administratifs de communes. Dans ces cas-là, nous avons choisi de retenir la dernière commune remontée dans DA_PRA_R. 
2. Certains PFS_PFS_NUM continuent d'être remontés chaque mois dans DA_PRA_R alors qu'ils sont en cessation d'activité, d'autres au contraire ne sont plus remontés du tout alors que leur début d'activité est récent. 
3. La cessation d'activité est déclarée par le médecin mais ne correspond pas à la cessation d'activité de fait : un médecin ayant pris sa retraite peut continuer à prescrire ou consulter