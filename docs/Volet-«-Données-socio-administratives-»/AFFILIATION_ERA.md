# Description de la table

Cette table permet de rendre compte des changements des différentes
caisses de l'assurance maladie à laquelle appartient une personne au
cours du temps.

| **Nom variable**               | **Description**                               | **Type**       | **Champ requis** | **Exemple** |
|--------------------------------|-----------------------------------------------|----------------|------------------|-------------|
| **affiliation_era_id**         | Identifiant unique<br>de la période<br>d'affiliation à une caisse | INTEGER        | Oui              |             |
| **ben_nir_psa**                | Pseudo NIR<br>de l'individu                   | VARCHAR(20)    | Oui              | YYYYYYY     |
| **ben_rng_gem**                | Rang gémellaire<br>de l'individu              | VARCHAR(1)     | Oui              | 1           |
| **affiliation_start_year**     | Année d'ouverture<br>des droits<br>pour le régime<br>ou la complémentaire santé | INTEGER | Oui | 2012 |
| **affiliation_start_month**    | Mois d'ouverture<br>des droits<br>pour le régime | INTEGER      | Non              |             |
| **affiliation_end_year**       | Année de fermeture<br>des droits<br>pour le régime | INTEGER      | Non              |             |
| **affiliation_end_month**      | Mois de fermeture<br>des droits              | INTEGER        | Non              |             |
| **affiliation_scheme**         | Caisse primaire<br>d'assurance maladie (CPAM)<br>au cours de la période | VARCHAR(20) | Oui |             |
| **affiliation_scheme_category**| Grand régime<br>d'affiliation<br>au cours de la période | VARCHAR(3) | Oui | '01M' |
| **is_self_employed**           | Top statut<br>d'indépendant                  | BOOLEAN        | Non              |             |

# Description des transformations à partir du SNDS

| **Nom variable**               | **Tables sources utilisées** | **Variables utilisées**  | **Règles de la transformation** |
|--------------------------------|-----------------------------|--------------------------|---------------------------------|
| **affiliation_era_id**         |                             |                          |                                 |
| **ben_nir_psa**                | IR_BEN_R                   | ben_nir_psa              |                                 |
| **ben_rng_gem**                | IR_BEN_R                   | ben_rng_gem              |                                 |
| **affiliation_start_year**     | ER_PRS_F                   | ER_PRS_F:exe_soi_dtd     |                                 |
| **affiliation_start_month**    | ER_PRS_F                   | ER_PRS_F:exe_soi_dtd     |                                 |
| **affiliation_end_year**       | ER_PRS_F                   | ER_PRS_F:exe_soi_dtd     |                                 |
| **affiliation_end_month**      | ER_PRS_F                   | ER_PRS_F:exe_soi_dtd     |                                 |
| **affiliation_scheme**         | ER_PRS_F                   | ORG_CLE_NEW              |                                 |
| **affiliation_scheme_category**| ER_PRS_F                   | ORG_CLE_NEW              |                                 |
| **is_self_employed**           |                             |                          |                                 |
